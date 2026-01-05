

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_flip_flop is
end tb_flip_flop;

architecture arch_tb_flip_flop of tb_flip_flop is
    
    component flip_flop is
        Generic (
            WIDTH : integer := 8;
            INIT_VALUE : std_logic_vector(7 downto 0) := (others => '0')
        );
        Port (
            CLK : in std_logic;
            RST : in std_logic;
            EN : in std_logic;
            D : in std_logic_vector(WIDTH-1 downto 0);
            Q : out std_logic_vector(WIDTH-1 downto 0)
        );
    end component;
    
    signal clk : std_logic := '0';
    signal rst : std_logic := '1';
    signal en : std_logic := '0';
    signal d : std_logic_vector(7 downto 0) := (others => '0');
    signal q : std_logic_vector(7 downto 0);
    
    constant CLK_PERIOD : time := 10 ns;
    
begin
    
    UUT : flip_flop
        generic map (WIDTH => 8, INIT_VALUE => (others => '0'))
        port map (CLK => clk, RST => rst, EN => en, D => d, Q => q);
    
 
    clk_process : process
    begin
        clk <= '0';
        wait for CLK_PERIOD/2;
        clk <= '1';
        wait for CLK_PERIOD/2;
    end process;
    

    stim_process : process
    begin
        -- test 1 :
        report "Test 1 : Reset asynchrone";
        rst <= '1';
        en <= '0';
        d <= (others => '0');
        wait for CLK_PERIOD;
        assert q = "00000000" report "ERREUR : Reset failed" severity error;
        
        -- test 2 : vérifier que sans EN, la sortie ne change pas
        report "Test 2 : Pas de changement sans EN";
        rst <= '0';
        en <= '0';
        d <= x"AA";
        wait for CLK_PERIOD;
        assert q = "00000000" report "ERREUR : Q devrait rester 0" severity error;
        
        -- test 3 :charger une valeur
        report "Test 3 : Charger une valeur";
        en <= '1';
        d <= x"55";
        wait for CLK_PERIOD;
        assert q = x"55" report "ERREUR : Q devrait être 0x55" severity error;
        
        -- test 4 : charger une autre valeur
        report "Test 4 : Charger une autre valeur";
        d <= x"AA";
        wait for CLK_PERIOD;
        assert q = x"AA" report "ERREUR : Q devrait être 0xAA" severity error;
        
        -- test 5 : reset asynch pendant le fonctionnement
        report "Test 5 : Reset asynchrone";
        rst <= '1';
        wait for 2 ns;
        assert q = "00000000" report "ERREUR : Reset asynchrone failed" severity error;
        
        report "Tous les tests du flip-flop sont passés !";
        wait;
    end process;

end arch_tb_flip_flop;
