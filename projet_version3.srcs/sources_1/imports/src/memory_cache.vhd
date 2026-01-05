

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity memory_cache is
    Generic (
        IMG_WIDTH : integer := 128;
        PIXEL_WIDTH : integer := 8
    );
    Port (
        CLK : in std_logic;
        RST : in std_logic;
        EN : in std_logic;
        PIXEL_IN : in std_logic_vector(PIXEL_WIDTH-1 downto 0);
        
        -- fenetre 3x3 : p8 p7 p6
        --               p5 p4 p3
        --               p2 p1 p0
        P0 : out std_logic_vector(PIXEL_WIDTH-1 downto 0);
        P1 : out std_logic_vector(PIXEL_WIDTH-1 downto 0);
        P2 : out std_logic_vector(PIXEL_WIDTH-1 downto 0);
        P3 : out std_logic_vector(PIXEL_WIDTH-1 downto 0);
        P4 : out std_logic_vector(PIXEL_WIDTH-1 downto 0);
        P5 : out std_logic_vector(PIXEL_WIDTH-1 downto 0);
        P6 : out std_logic_vector(PIXEL_WIDTH-1 downto 0);
        P7 : out std_logic_vector(PIXEL_WIDTH-1 downto 0);
        P8 : out std_logic_vector(PIXEL_WIDTH-1 downto 0);
        
        VALID : out std_logic
    );
end memory_cache;

architecture memory_cache_arch of memory_cache is
    
  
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
    
  
    signal line1_out : std_logic_vector(PIXEL_WIDTH-1 downto 0);
    signal line2_out : std_logic_vector(PIXEL_WIDTH-1 downto 0);
    signal line3_out : std_logic_vector(PIXEL_WIDTH-1 downto 0);
    
    signal line1_tap0, line1_tap1, line1_tap2 : std_logic_vector(PIXEL_WIDTH-1 downto 0);
    signal line2_tap0, line2_tap1, line2_tap2 : std_logic_vector(PIXEL_WIDTH-1 downto 0);
    signal line3_tap0, line3_tap1, line3_tap2 : std_logic_vector(PIXEL_WIDTH-1 downto 0);
    
    signal pixel_count : integer range 0 to IMG_WIDTH*3 := 0;
    signal valid_int : std_logic := '0';
    
begin
    
    -- 3 lignes de delai
    DELAY_LINE_1 : delay_line
        generic map (DEPTH => IMG_WIDTH, WIDTH => PIXEL_WIDTH)
        port map (
            CLK => CLK, RST => RST, EN => EN,
            DATA_IN => PIXEL_IN,
            DATA_OUT => line1_out,
            TAP_0 => line1_tap0,
            TAP_1 => line1_tap1,
            TAP_2 => line1_tap2
        );
    
    DELAY_LINE_2 : delay_line
        generic map (DEPTH => IMG_WIDTH, WIDTH => PIXEL_WIDTH)
        port map (
            CLK => CLK, RST => RST, EN => EN,
            DATA_IN => line1_out,
            DATA_OUT => line2_out,
            TAP_0 => line2_tap0,
            TAP_1 => line2_tap1,
            TAP_2 => line2_tap2
        );
    
    DELAY_LINE_3 : delay_line
        generic map (DEPTH => IMG_WIDTH, WIDTH => PIXEL_WIDTH)
        port map (
            CLK => CLK, RST => RST, EN => EN,
            DATA_IN => line2_out,
            DATA_OUT => line3_out,
            TAP_0 => line3_tap0,
            TAP_1 => line3_tap1,
            TAP_2 => line3_tap2
        );
    
 
    process(CLK, RST)
    begin
        if RST = '1' then
            pixel_count <= 0;
            valid_int <= '0';
        elsif rising_edge(CLK) then
            if EN = '1' then
                if pixel_count < IMG_WIDTH*2 then
                    pixel_count <= pixel_count + 1;
                    valid_int <= '0';
                else
                    valid_int <= '1';
                end if;
            end if;
        end if;
    end process;
    

    P8 <= line3_tap2;
    P7 <= line3_tap1;
    P6 <= line3_tap0;
    
    -- ligne 2
    P5 <= line2_tap2;
    P4 <= line2_tap1;
    P3 <= line2_tap0;
    
    -- ligne 1
    P2 <= line1_tap2;
    P1 <= line1_tap1;
    P0 <= line1_tap0;
    
    VALID <= valid_int;

end memory_cache_arch;
