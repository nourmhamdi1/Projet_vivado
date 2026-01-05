

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity flip_flop is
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
end flip_flop;

architecture flip_flop_arch of flip_flop is
    signal data_reg : std_logic_vector(WIDTH-1 downto 0) := INIT_VALUE;
begin
    
    process(CLK, RST)
    begin
        if RST = '1' then
            data_reg <= INIT_VALUE;
        elsif rising_edge(CLK) then
            if EN = '1' then
                data_reg <= D;
            end if;
        end if;
    end process;
    
    Q <= data_reg;

end flip_flop_arch;
