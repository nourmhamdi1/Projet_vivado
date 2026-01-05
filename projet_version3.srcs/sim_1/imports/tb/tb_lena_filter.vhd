

library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;
use ieee.std_logic_textio.all;

entity tb_lena_filter is       
end tb_lena_filter;

architecture arch_tb_lena_filter of tb_lena_filter is
    
    component top_filter is
        Generic (
            IMG_WIDTH : integer := 128;
            IMG_HEIGHT : integer := 128;
            PIXEL_WIDTH : integer := 8
        );
        Port (
            CLK : in std_logic;
            RST : in std_logic;
            EN : in std_logic;
            PIXEL_IN : in std_logic_vector(PIXEL_WIDTH-1 downto 0);
            FILTER_SEL : in std_logic_vector(1 downto 0);
            PIXEL_OUT : out std_logic_vector(PIXEL_WIDTH-1 downto 0);
            VALID_OUT : out std_logic
        );
    end component;
    
    -- signaux de test
    signal clk : std_logic := '0';
    signal rst : std_logic := '1';
    signal en : std_logic := '0';
    signal pixel_in : std_logic_vector(7 downto 0) := (others => '0');
    signal pixel_out : std_logic_vector(7 downto 0);
    signal filter_sel : std_logic_vector(1 downto 0) := "00";  -- filtre moyenne
    signal valid_out : std_logic;
    
    constant CLK_PERIOD : time := 10 ns;
    
begin
    
   
    UUT: top_filter
        generic map (
            IMG_WIDTH => 128,
            IMG_HEIGHT => 128,
            PIXEL_WIDTH => 8
        )
        port map (
            CLK => clk,
            RST => rst,
            EN => en,
            PIXEL_IN => pixel_in,
            FILTER_SEL => filter_sel,
            PIXEL_OUT => pixel_out,
            VALID_OUT => valid_out
        );
    
  
    clk_process : process
    begin
        clk <= '0';
        wait for CLK_PERIOD/2;
        clk <= '1';
        wait for CLK_PERIOD/2;
    end process;
    
    -- process de lecture et traitement de l image
    image_process : process
        file input_file : text;
        file output_file : text;
        variable input_line : line;
        variable output_line : line;
        variable pixel_var : std_logic_vector(7 downto 0);
        variable pixel_count : integer := 0;
        variable valid_count : integer := 0;
    begin
      
        report "Début du test de filtrage d'image Lena";
        rst <= '1';
        en <= '0';
        filter_sel <= "00";  -- filltre moyenne
        wait for CLK_PERIOD * 10;
        
      
        rst <= '0';
        en <= '1';
        wait for CLK_PERIOD;
        
        -- ouvrir les fichiers
        file_open(input_file, "data/Lena128x128g_8bits.dat", read_mode);
        file_open(output_file, "data/Lena128x128g_8bits_filtered.dat", write_mode);
        
        report "Lecture de l'image d'entrée...";
        
        -- lire et traiter chaque pixel
        while not endfile(input_file) loop
            readline(input_file, input_line);
            read(input_line, pixel_var);
            
            pixel_in <= pixel_var;
            pixel_count := pixel_count + 1;
            
            wait for CLK_PERIOD;
            
            -- ecrire le pixel filtr�e  si valide
            if valid_out = '1' then
                write(output_line, pixel_out, right, 2);
                writeline(output_file, output_line);
                valid_count := valid_count + 1;
            end if;
        end loop;
        
        file_close(input_file);
        file_close(output_file);
        
        report "Traitement terminé";
        report "Pixels lus : " & integer'image(pixel_count);
        report "Pixels filtrés : " & integer'image(valid_count);
        
        wait;
    end process;

end arch_tb_lena_filter;
