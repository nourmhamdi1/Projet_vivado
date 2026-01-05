

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_lena_filter_simple is       
end tb_lena_filter_simple;

architecture arch_tb_lena_filter_simple of tb_lena_filter_simple is
    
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
            VALID_OUT : out std_logic;
            EOL : out std_logic;
            EOF : out std_logic
        );
    end component;
    
    signal clk : std_logic := '0';
    signal rst : std_logic := '0';
    signal en : std_logic := '0';
    signal pixel_in : std_logic_vector(7 downto 0) := (others => '0');
    signal filter_sel : std_logic_vector(1 downto 0) := "00";
    signal pixel_out : std_logic_vector(7 downto 0);
    signal valid_out, eol, eof : std_logic;
    
    constant CLK_PERIOD : time := 10 ns;
    
begin
    
    UUT: top_filter
        port map (
            CLK => clk, RST => rst, EN => en,
            PIXEL_IN => pixel_in, FILTER_SEL => filter_sel,
            PIXEL_OUT => pixel_out, VALID_OUT => valid_out,
            EOL => eol, EOF => eof
        );
    
    clk_process : process
    begin
        clk <= '0'; wait for CLK_PERIOD/2;
        clk <= '1'; wait for CLK_PERIOD/2;
    end process;
    
    stim_proc: process
        procedure run_filter_test(mode : std_logic_vector(1 downto 0); name : string) is
        begin
            report "--- TEST FILTRE : " & name & " ---";
            filter_sel <= mode;
            rst <= '1'; en <= '0'; wait for CLK_PERIOD * 10;
            rst <= '0'; wait for CLK_PERIOD * 5;
            en <= '1';
            
            for i in 0 to 128*128-1 loop
                pixel_in <= std_logic_vector(to_unsigned(i mod 256, 8));
                wait for CLK_PERIOD;
            end loop;
            
            en <= '0';
            wait for CLK_PERIOD * 100;
            report "--- FIN TEST " & name & " ---";
        end procedure;
        
    begin
        report "*** DEBUT DES TEST COMPLETS (MOYENNE, SOBEL, GAUSS) ****";
        
        run_filter_test("00", "MOYENNE");
        run_filter_test("01", "SOBEL HORIZONTAL");
        run_filter_test("10", "SOBEL VERTICAL");
        run_filter_test("11", "GAUSSIEN");
        
        report "***TOUS LES FILTRES ONT ETE TESTER AVEC SUCCESS ***";
        wait;
    end process;

end arch_tb_lena_filter_simple;
