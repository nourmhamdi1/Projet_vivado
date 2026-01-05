

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_delay_line is
end tb_delay_line;

architecture arch_tb_delay_line of tb_delay_line is
    
    component delay_line is
        Generic (
            DEPTH : integer := 128;
            WIDTH : integer := 8
        );
        Port (
            CLK : in std_logic;
            RST : in std_logic;
            EN : in std_logic;
            DATA_IN : in std_logic_vector(WIDTH-1 downto 0);
            DATA_OUT : out std_logic_vector(WIDTH-1 downto 0);
            TAP_0 : out std_logic_vector(WIDTH-1 downto 0);
            TAP_1 : out std_logic_vector(WIDTH-1 downto 0);
            TAP_2 : out std_logic_vector(WIDTH-1 downto 0)
        );
    end component;
    
    signal clk : std_logic := '0';
    signal rst : std_logic := '1';
    signal en : std_logic := '0';
    signal data_in : std_logic_vector(7 downto 0) := (others => '0');
    signal data_out : std_logic_vector(7 downto 0);
    signal tap_0 : std_logic_vector(7 downto 0);
    signal tap_1 : std_logic_vector(7 downto 0);
    signal tap_2 : std_logic_vector(7 downto 0);
    
    constant CLK_PERIOD : time := 10 ns;
    
begin
    
    UUT : delay_line
        generic map (DEPTH => 8, WIDTH => 8)
        port map (
            CLK => clk, RST => rst, EN => en,
            DATA_IN => data_in,
            DATA_OUT => data_out,
            TAP_0 => tap_0,
            TAP_1 => tap_1,
            TAP_2 => tap_2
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
        -- test : reset
        report "Test 1 : Reset";
        rst <= '1';
        en <= '0';
        wait for CLK_PERIOD;
        assert tap_0 = x"00" report "ERREUR : TAP_0 devrait etre 0 apres  reset" severity error;
        
        -- test 2 : charger des vals
        report "Test 2 : Charger des valeurs";
        rst <= '0';
        en <= '1';
        
        -- charger 0x11
        data_in <= x"11";
        wait for CLK_PERIOD;
        assert tap_0 = x"11" report "ERREUR : TAP_0 devrait etre  0x11" severity error;
        
        -- charger 0x22
        data_in <= x"22";
        wait for CLK_PERIOD;
        assert tap_0 = x"22" report "ERREUR : TAP_0 devrait etre 0x22" severity error;
        assert tap_1 = x"11" report "ERREUR : TAP_1 devrai  etre  0x11" severity error;
        
        -- charger 0x33
        data_in <= x"33";
        wait for CLK_PERIOD;
        assert tap_0 = x"33" report "ERREUR : TAP_0 devrait etre 0x33" severity error;
        assert tap_1 = x"22" report "ERREUR : TAP_1 devrait etre 0x22" severity error;
        assert tap_2 = x"11" report "ERREUR : TAP_2 devrait etre  0x11" severity error;
        
        -- test 3 : verifier  le decalge 
        report "Test 3 : Vérifier le décalage";
        data_in <= x"44";
        wait for CLK_PERIOD;
        assert tap_0 = x"44" report "ERREUR : TAP_0 devrait etre  0x44" severity error;
        assert tap_1 = x"33" report "ERREUR : TAP_1 devrait etre  0x33" severity error;
        assert tap_2 = x"22" report "ERREUR : TAP_2 devrait etre  0x22" severity error;
        
        -- test 4 : desactiver EN
        report "Test 4 : desactiver   EN";
        en <= '0';
        data_in <= x"FF";
        wait for CLK_PERIOD;
        assert tap_0 = x"44" report "ERREUR : TAP_0 devrait rester 0x44" severity error;
        assert tap_1 = x"33" report "ERREUR : TAP_1 devrait rester 0x33" severity error;
        
        report "Tous les tests de la ligne de delais sont passe�s  !";
        wait;
    end process;

end arch_tb_delay_line;
