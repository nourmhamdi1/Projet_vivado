

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity add_pixels_pipeline is
    Port ( 
        CLK : in std_logic;
        RST : in std_logic;
        EN : in std_logic;
        
        -- entrees  : 4 pixels a additionner
        A : in STD_LOGIC_VECTOR(7 downto 0);
        B : in STD_LOGIC_VECTOR(7 downto 0);
        C : in STD_LOGIC_VECTOR(7 downto 0);
        D : in STD_LOGIC_VECTOR(7 downto 0);
        
        -- sorties
        S : out STD_LOGIC_VECTOR(10 downto 0);      -- somme brute 
        S_norm : out STD_LOGIC_VECTOR(7 downto 0)   -- somme normalisée 
    );
end add_pixels_pipeline;

architecture add_pixels_pipeline_arch of add_pixels_pipeline is
    
    -- signaux internes du pipeline
    signal temp1_1 : STD_LOGIC_VECTOR(8 downto 0);  
    signal temp1_2 : STD_LOGIC_VECTOR(8 downto 0);  
    signal temp2_1 : STD_LOGIC_VECTOR(10 downto 0); 
    
    signal A_format : STD_LOGIC_VECTOR(8 downto 0);
    signal B_format : STD_LOGIC_VECTOR(8 downto 0);
    signal C_format : STD_LOGIC_VECTOR(8 downto 0);
    signal D_format : STD_LOGIC_VECTOR(8 downto 0);
    
begin
    
    -- frmatage des entrees
    A_format <= ('0' & A);
    B_format <= ('0' & B);
    C_format <= ('0' & C);
    D_format <= ('0' & D);
    
    -- pipeline a 2 étages 
    process(CLK, RST)
    begin
        if RST = '1' then
            temp1_1 <= (others => '0');
            temp1_2 <= (others => '0');
            temp2_1 <= (others => '0');
        elsif rising_edge(CLK) then
            if EN = '1' then
                -- etage 1  : additions partielles
                temp1_1 <= A_format + B_format;
                temp1_2 <= C_format + D_format;
                
                --etage  2 : addition finale
              
                temp2_1 <= (temp1_1(8) & temp1_1) + (temp1_2(8) & temp1_2);
            end if;
        end if;
    end process;
    
  
    S <= temp2_1;
    
  
    -- pour la moyenne de 4 pixels : som/4 
    S_norm <= temp2_1(10 downto 3);  
    
   

end add_pixels_pipeline_arch;
