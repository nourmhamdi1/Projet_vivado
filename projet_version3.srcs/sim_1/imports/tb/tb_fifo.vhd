

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.std_logic_unsigned.all;
USE ieee.numeric_std.ALL;
 
ENTITY tb_fifo IS
END tb_fifo;
 
ARCHITECTURE tb_fifo_arch OF tb_fifo IS 
 
  
    COMPONENT fifo_line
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
    END COMPONENT;
    
  
    signal rst : STD_LOGIC := '1';
    signal wr_clk : STD_LOGIC := '0';
    signal rd_clk : STD_LOGIC := '0';
    signal din : STD_LOGIC_VECTOR(7 DOWNTO 0) := (others => '0');
    signal wr_en : STD_LOGIC := '0';
    signal rd_en : STD_LOGIC := '0';
    signal dout : STD_LOGIC_VECTOR(7 DOWNTO 0);
    signal full : STD_LOGIC;
    signal empty : STD_LOGIC;
    signal wr_count : STD_LOGIC_VECTOR(7 DOWNTO 0);
    signal rd_count : STD_LOGIC_VECTOR(7 DOWNTO 0);
    

    constant clk_period_wr : time := 10 ns;
    constant clk_period_rd : time := 33 ns;
 
BEGIN
 
 
    UUT: fifo_line
        generic map (DEPTH => 128, WIDTH => 8)
        port map (
            CLK_WR => wr_clk,
            CLK_RD => rd_clk,
            RST => rst,
            WR_EN => wr_en,
            RD_EN => rd_en,
            DATA_IN => din,
            DATA_OUT => dout,
            FULL => full,
            EMPTY => empty,
            WR_COUNT => wr_count,
            RD_COUNT => rd_count
        );
    
  
    wr_clk_process : process
    begin
        wr_clk <= '0';
        wait for clk_period_wr/2;
        wr_clk <= '1';
        wait for clk_period_wr/2;
    end process;
 
    -- horloge de lecture
    rd_clk_process : process
    begin
        rd_clk <= '0';
        wait for clk_period_rd/2;
        rd_clk <= '1';
        wait for clk_period_rd/2;
    end process;
    
  
    stim_proc: process
    begin
        -- test 1 : init et reset
        report "Test 1 : Reset initial";
        rst <= '1';
        din <= (others => '1');
        wr_en <= '0';
        rd_en <= '0';
        wait for 200 ns;
        rst <= '0';
        wait for clk_period_wr*10;
        
        -- test 2 : attendre que la fifo  soit vide
        report "Test 2 : verifier  FIFO vide";
        wait until (full='0' and empty='1');
        wait for clk_period_wr*5;
        
        -- test 3 : écrire les données 
        report "Test 3 : écrire des donnÃ©es dans la FIFO";
        wait until (wr_clk'event and wr_clk ='1');
        wait for 2 ns;
        
        din <= x"AA";	
        wr_en <= '1';	
        wait for clk_period_wr*1;
        
        din <= x"04";	
        wait for clk_period_wr*1;
        
        din <= x"05";	
        wait for clk_period_wr*1;
        
        din <= x"06";	
        wait for clk_period_wr*1;
        
        din <= x"07";	
        wr_en <= '0';	
        wait for clk_period_wr*5;
        
        -- test 4 : Lire les données 
        report "Test 4 : Lire les données de la FIFO";
        rd_en <= '1';
        wait for clk_period_rd*10;
        rd_en <= '0';
        wait for clk_period_rd*5;
        
        report "Test FIFO terminé avec succes ";
        wait;
    end process;

END tb_fifo_arch;
