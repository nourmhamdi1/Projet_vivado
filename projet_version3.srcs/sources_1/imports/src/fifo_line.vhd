

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity fifo_line is
    Generic (
        DEPTH : integer := 128;
        WIDTH : integer := 8
    );
    Port (
        CLK_WR : in std_logic;
        CLK_RD : in std_logic;
        RST : in std_logic;
        WR_EN : in std_logic;
        RD_EN : in std_logic;
        DATA_IN : in std_logic_vector(WIDTH-1 downto 0);
        DATA_OUT : out std_logic_vector(WIDTH-1 downto 0);
        FULL : out std_logic;
        EMPTY : out std_logic;
        WR_COUNT : out std_logic_vector(7 downto 0);
        RD_COUNT : out std_logic_vector(7 downto 0)
    );
end fifo_line;

architecture fifo_line_arch of fifo_line is
    type fifo_mem is array (0 to DEPTH-1) of std_logic_vector(WIDTH-1 downto 0);
    signal mem : fifo_mem := (others => (others => '0'));
    signal wr_ptr : std_logic_vector(7 downto 0) := (others => '0');
    signal rd_ptr : std_logic_vector(7 downto 0) := (others => '0');
    signal wr_count : std_logic_vector(7 downto 0) := (others => '0');
    signal rd_count : std_logic_vector(7 downto 0) := (others => '0');
    
begin
    
    -- proc d ecritures 
    process(CLK_WR, RST)
    begin
        if RST = '1' then
            wr_ptr <= (others => '0');
            wr_count <= (others => '0');
        elsif rising_edge(CLK_WR) then
            if WR_EN = '1' and FULL = '0' then
                mem(conv_integer(wr_ptr)) <= DATA_IN;
                wr_ptr <= wr_ptr + 1;
                wr_count <= wr_count + 1;
            end if;
        end if;
    end process;
    
    -- Process de lecture 
    process(CLK_RD, RST)
    begin
        if RST = '1' then
            rd_ptr <= (others => '0');
            rd_count <= (others => '0');
        elsif rising_edge(CLK_RD) then
            if RD_EN = '1' and EMPTY = '0' then
                rd_ptr <= rd_ptr + 1;
                rd_count <= rd_count + 1;
            end if;
        end if;
    end process;
    
    
    FULL <= '1' when (wr_count = DEPTH) else '0';
    EMPTY <= '1' when (wr_count = rd_count) else '0';
    
    DATA_OUT <= mem(conv_integer(rd_ptr));
    WR_COUNT <= wr_count;
    RD_COUNT <= rd_count;

end fifo_line_arch;
