
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity tb_filter_pipeline is
end tb_filter_pipeline;

architecture arch_tb_filter_pipeline of tb_filter_pipeline is
    
    component filter_pipeline is
        Port (
            CLK : in std_logic;
            RST : in std_logic;
            EN : in std_logic;
            P0 : in std_logic_vector(7 downto 0);
            P1 : in std_logic_vector(7 downto 0);
            P2 : in std_logic_vector(7 downto 0);
            P3 : in std_logic_vector(7 downto 0);
            P4 : in std_logic_vector(7 downto 0);
            P5 : in std_logic_vector(7 downto 0);
            P6 : in std_logic_vector(7 downto 0);
            P7 : in std_logic_vector(7 downto 0);
            P8 : in std_logic_vector(7 downto 0);
            FILTER_SEL : in std_logic_vector(1 downto 0);
            PIXEL_OUT : out std_logic_vector(7 downto 0);
            VALID_OUT : out std_logic
        );
    end component;
    
    signal clk : std_logic := '0';
    signal rst : std_logic := '1';
    signal en : std_logic := '0';
    signal p0, p1, p2, p3, p4, p5, p6, p7, p8 : std_logic_vector(7 downto 0);
    signal filter_sel : std_logic_vector(1 downto 0);
    signal pixel_out : std_logic_vector(7 downto 0);
    signal valid_out : std_logic;
    
    constant CLK_PERIOD : time := 10 ns;
    
begin
    
    UUT : filter_pipeline
        port map (
            CLK => clk, RST => rst, EN => en,
            P0 => p0, P1 => p1, P2 => p2,
            P3 => p3, P4 => p4, P5 => p5,
            P6 => p6, P7 => p7, P8 => p8,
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
    

    stim_process : process
    begin
      
        report "Test 1 : Reset";
        rst <= '1';
        en <= '0';
        filter_sel <= "00";
        p0 <= x"00"; p1 <= x"00"; p2 <= x"00";
        p3 <= x"00"; p4 <= x"00"; p5 <= x"00";
        p6 <= x"00"; p7 <= x"00"; p8 <= x"00";
        wait for CLK_PERIOD;
        
        -- test 2 : filtre moyenne avec tous les pixels = 100
        report "Test 2 : Filtre moyenne ";
        rst <= '0';
        en <= '1';
        filter_sel <= "11";
        p0 <= x"64"; p1 <= x"64"; p2 <= x"64";
        p3 <= x"64"; p4 <= x"64"; p5 <= x"64";
        p6 <= x"64"; p7 <= x"64"; p8 <= x"64";
        wait for CLK_PERIOD * 4;
        report "RÃ©sultat : " & integer'image(conv_integer(pixel_out));
        
        -- test 3 : filtre moyenne avec pixels differents
        report "Test 3 : filtre moyenne pixel differents ";
        p0 <= x"00"; p1 <= x"10"; p2 <= x"20";
        p3 <= x"30"; p4 <= x"40"; p5 <= x"50";
        p6 <= x"60"; p7 <= x"70"; p8 <= x"80";
        wait for CLK_PERIOD * 4;
        report "Résultat : " & integer'image(conv_integer(pixel_out));
        
        -- test 4 : verif VALID_OUT
        report "Test 4 : verifier  VALID_OUT";
        en <= '0';
        wait for CLK_PERIOD;
        assert valid_out = '0' report "ERREUR : VALID_OUT devrait etre0 quand EN=0" severity error;
        
        report "Tous les tests du pipeline de filtrage sont passées !";
        wait;
    end process;

end arch_tb_filter_pipeline;
