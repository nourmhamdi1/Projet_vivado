

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity filter_pipeline is
    Port (
        CLK : in std_logic;
        RST : in std_logic;
        EN : in std_logic;
        
        -- fenetre 3x3 d entrée
        P0 : in std_logic_vector(7 downto 0);
        P1 : in std_logic_vector(7 downto 0);
        P2 : in std_logic_vector(7 downto 0);
        P3 : in std_logic_vector(7 downto 0);
        P4 : in std_logic_vector(7 downto 0);
        P5 : in std_logic_vector(7 downto 0);
        P6 : in std_logic_vector(7 downto 0);
        P7 : in std_logic_vector(7 downto 0);
        P8 : in std_logic_vector(7 downto 0);
        
        -- selection du filtre 
        FILTER_SEL : in std_logic_vector(1 downto 0);
        
        
        PIXEL_OUT : out std_logic_vector(7 downto 0);
        VALID_OUT : out std_logic
    );
end filter_pipeline;

architecture filter_pipeline_arch of filter_pipeline is
    
    -- types pour les coeffs
    type coef_array is array (0 to 8) of integer;
    signal current_coefs : coef_array;
    
    -- signaux du pipeline
    type mult_array is array (0 to 8) of signed(16 downto 0);
    signal mult_stage : mult_array;
    
    signal sum_stage1 : signed(17 downto 0);
    signal sum_stage2 : signed(18 downto 0);
    
    signal valid_pipe : std_logic_vector(3 downto 0);
    signal filter_sel_pipe : std_logic_vector(7 downto 0); 
    
begin
    
    -- selection  des coefficients selon FILTER_SEL
    process(FILTER_SEL)
    begin
        case FILTER_SEL is
            when "00" => -- moyenne (1,1,1, 1,1,1, 1,1,1)/9
                current_coefs <= (1, 1, 1, 1, 1, 1, 1, 1, 1);
            when "01" => -- sobel horizonta (-1,0,1, -2,0,2, -1,0,1)
                current_coefs <= (-1, 0, 1, -2, 0, 2, -1, 0, 1);
            when "10" => -- sobel vertical (-1,-2,-1, 0,0,0, 1,2,1)
                current_coefs <= (-1, -2, -1, 0, 0, 0, 1, 2, 1);
            when "11" => -- gauss (1,2,1, 2,4,2, 1,2,1)/16
                current_coefs <= (1, 2, 1, 2, 4, 2, 1, 2, 1);
            when others =>
                current_coefs <= (0, 0, 0, 0, 1, 0, 0, 0, 0); 
        end case;
    end process;
    
    
    process(CLK, RST)
        variable temp_sum1 : signed(17 downto 0);
        variable temp_sum2 : signed(18 downto 0);
    begin
        if RST = '1' then
            mult_stage <= (others => (others => '0'));
            sum_stage1 <= (others => '0');
            sum_stage2 <= (others => '0');
            valid_pipe <= (others => '0');
            filter_sel_pipe <= (others => '0');
            PIXEL_OUT <= (others => '0');
            VALID_OUT <= '0';
        elsif rising_edge(CLK) then
            if EN = '1' then
                --etage 1 : multiplication (coeffs * pixels)
                mult_stage(0) <= signed("0" & P0) * to_signed(current_coefs(0), 8);
                mult_stage(1) <= signed("0" & P1) * to_signed(current_coefs(1), 8);
                mult_stage(2) <= signed("0" & P2) * to_signed(current_coefs(2), 8);
                mult_stage(3) <= signed("0" & P3) * to_signed(current_coefs(3), 8);
                mult_stage(4) <= signed("0" & P4) * to_signed(current_coefs(4), 8);
                mult_stage(5) <= signed("0" & P5) * to_signed(current_coefs(5), 8);
                mult_stage(6) <= signed("0" & P6) * to_signed(current_coefs(6), 8);
                mult_stage(7) <= signed("0" & P7) * to_signed(current_coefs(7), 8);
                mult_stage(8) <= signed("0" & P8) * to_signed(current_coefs(8), 8);
                
                -- etage2 : somme partielle
                temp_sum1 := (others => '0');
                for i in 0 to 4 loop
                    temp_sum1 := temp_sum1 + resize(mult_stage(i), 18);
                end loop;
                sum_stage1 <= temp_sum1;
                
                -- etage3 : somme finale
                temp_sum2 := resize(sum_stage1, 19);
                for i in 5 to 8 loop
                    temp_sum2 := temp_sum2 + resize(mult_stage(i), 19);
                end loop;
                sum_stage2 <= temp_sum2;
                
       
                filter_sel_pipe <= filter_sel_pipe(5 downto 0) & FILTER_SEL;
                
                -- etage 4 : normalisation et sortie
                case filter_sel_pipe(7 downto 6) is
                    when "00" => 
                        PIXEL_OUT <= std_logic_vector(abs(sum_stage2(10 downto 3)));
                    when "11" => 
                        PIXEL_OUT <= std_logic_vector(abs(sum_stage2(11 downto 4)));
                    when others => 
                        if sum_stage2 < 0 then
                            PIXEL_OUT <= std_logic_vector(abs(sum_stage2(7 downto 0)));
                        else
                            if sum_stage2 > 255 then
                                PIXEL_OUT <= x"FF";
                            else
                                PIXEL_OUT <= std_logic_vector(sum_stage2(7 downto 0));
                            end if;
                        end if;
                end case;
                
                valid_pipe <= valid_pipe(2 downto 0) & '1';
            else
                valid_pipe <= valid_pipe(2 downto 0) & '0';
            end if;
            
            VALID_OUT <= valid_pipe(3);
        end if;
    end process;

end filter_pipeline_arch;
