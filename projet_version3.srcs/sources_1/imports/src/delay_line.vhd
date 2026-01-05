

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity delay_line is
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
end delay_line;

architecture delay_line_arch of delay_line is
    type shift_reg_array is array (0 to DEPTH-1) of std_logic_vector(WIDTH-1 downto 0);
    signal shift_reg : shift_reg_array := (others => (others => '0'));
begin
    
    process(CLK, RST)
    begin
        if RST = '1' then
            shift_reg <= (others => (others => '0'));
        elsif rising_edge(CLK) then
            if EN = '1' then
                -- decalage a droite 
                for i in DEPTH-1 downto 1 loop
                    shift_reg(i) <= shift_reg(i-1);
                end loop;
                shift_reg(0) <= DATA_IN;
            end if;
        end if;
    end process;
    
  
    DATA_OUT <= shift_reg(DEPTH-1);
    TAP_0 <= shift_reg(0);
    TAP_1 <= shift_reg(1);
    TAP_2 <= shift_reg(2);

end delay_line_arch;
