

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity tb_add_pixels is
end tb_add_pixels;

architecture arch_tb_add_pixels of tb_add_pixels is
    
    component add_pixels is
        Port (
            A : in STD_LOGIC_VECTOR(7 downto 0);
            B : in STD_LOGIC_VECTOR(7 downto 0);
            S : out STD_LOGIC_VECTOR(8 downto 0)
        );
    end component;
    
    signal a : std_logic_vector(7 downto 0) := (others => '0');
    signal b : std_logic_vector(7 downto 0) := (others => '0');
    signal s : std_logic_vector(8 downto 0);
    
begin
    
    UUT : add_pixels port map (A => a, B => b, S => s);
    
   
    stim_process : process
    begin
        -- test 1 : 0 + 0 = 0
        report "Test 1 : 0 + 0 = 0";
        a <= x"00";
        b <= x"00";
        wait for 1 ns;
        assert s = "000000000" report "ERREUR : 0 + 0 devrait egale  0" severity error;
     
        -- test 2 : 1 + 1 = 2
        report "Test 2 : 1 + 1 = 2";
        a <= x"01";
        b <= x"01";
        wait for 1 ns;
        assert s = "000000010" report "ERREUR : 1 + 1 devrait egale  2" severity error;
        
        -- test 3 : 255 + 0 = 255
        report "Test 3 : 255 + 0 = 255";
        a <= x"FF";
        b <= x"00";
        wait for 1 ns;
        assert s = "011111111" report "ERREUR : 255 + 0 devrait egale  255" severity error;
        
        -- test 4 : 255 + 255 = 510 
        report "Test 4 : 255 + 255 = 510";
        a <= x"FF";
        b <= x"FF";
        wait for 1 ns;
        assert s = "111111110" report "ERREUR : 255 + 255 devrai tegale  510" severity error;
        
        -- test 5 : 128 + 127 = 255
        report "Test 5 : 128 + 127 = 255";
        a <= x"80";
        b <= x"7F";
        wait for 1 ns;
        assert s = "011111111" report "ERREUR : 128 + 127 devrait egale  255" severity error;
        
        -- test 6 : 100 + 50 = 150
        report "Test 6 : 100 + 50 = 150";
        a <= x"64";
        b <= x"32";
        wait for 1 ns;
        assert s = "010010110" report "ERREUR : 100 + 50 devrai tegale l 150" severity error;
        
        report "Tous les tests de l'additionneur sont passees  !";
        wait;
    end process;

end arch_tb_add_pixels;
