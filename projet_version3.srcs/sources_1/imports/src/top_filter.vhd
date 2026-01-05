

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity top_filter is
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
        FILTER_SEL : in std_logic_vector(1 downto 0); -- connectee aux switches
        PIXEL_OUT : out std_logic_vector(PIXEL_WIDTH-1 downto 0);
        VALID_OUT : out std_logic;
        
       
        EOL : out std_logic; -- end of line
        EOF : out std_logic  -- end of frame
    );
end top_filter;

architecture top_filter_arch of top_filter is
    
    -- machine d état 
    type state_type is (IDLE, PROCESSING, DONE);
    signal current_state, next_state : state_type;
    
    -- compteurs pour la taille de l image 
    signal col_count : integer range 0 to IMG_WIDTH-1 := 0;
    signal row_count : integer range 0 to IMG_HEIGHT-1 := 0;
    
    
    signal p0, p1, p2, p3, p4, p5, p6, p7, p8 : std_logic_vector(PIXEL_WIDTH-1 downto 0);
    signal cache_valid : std_logic;
    signal internal_en : std_logic;
    
    component memory_cache is
        Generic (IMG_WIDTH : integer; PIXEL_WIDTH : integer);
        Port (
            CLK : in std_logic;
            RST : in std_logic;
            EN : in std_logic;
            PIXEL_IN : in std_logic_vector(PIXEL_WIDTH-1 downto 0);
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
    end component;
    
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
    
begin
    
    -- machine d etat 
    process(CLK, RST)
    begin
        if RST = '1' then
            current_state <= IDLE;
            col_count <= 0;
            row_count <= 0;
        elsif rising_edge(CLK) then
            current_state <= next_state;
            
            if current_state = PROCESSING and EN = '1' then
                -- gestion des compteurs
                if col_count = IMG_WIDTH - 1 then
                    col_count <= 0;
                    if row_count = IMG_HEIGHT - 1 then
                        row_count <= 0;
                    else
                        row_count <= row_count + 1;
                    end if;
                else
                    col_count <= col_count + 1;
                end if;
            end if;
        end if;
    end process;
    
    --  les transition d etats 
    process(current_state, EN, col_count, row_count)
    begin
        case current_state is
            when IDLE =>
                if EN = '1' then
                    next_state <= PROCESSING;
                else
                    next_state <= IDLE;
                end if;
                
            when PROCESSING =>
                if col_count = IMG_WIDTH - 1 and row_count = IMG_HEIGHT - 1 then
                    next_state <= DONE;
                else
                    next_state <= PROCESSING;
                end if;
                
            when DONE =>
                if EN = '0' then
                    next_state <= IDLE;
                else
                    next_state <= DONE;
                end if;
        end case;
    end process;
    
    -- signaux de sortie de la fsm 
    internal_en <= '1' when current_state = PROCESSING and EN = '1' else '0';
    EOL <= '1' when col_count = IMG_WIDTH - 1 else '0';
    EOF <= '1' when current_state = DONE else '0';
    
    -- mémoire cache  pour fenetre 3x3
    CACHE: memory_cache
        generic map (IMG_WIDTH => IMG_WIDTH, PIXEL_WIDTH => PIXEL_WIDTH)
        port map (
            CLK => CLK,
            RST => RST,
            EN => internal_en,
            PIXEL_IN => PIXEL_IN,
            P0 => p0, P1 => p1, P2 => p2,
            P3 => p3, P4 => p4, P5 => p5,
            P6 => p6, P7 => p7, P8 => p8,
            VALID => cache_valid
        );
    
    -- pipeline de filtrage complet
    PIPELINE: filter_pipeline
        port map (
            CLK => CLK,
            RST => RST,
            EN => cache_valid,
            P0 => p0, P1 => p1, P2 => p2,
            P3 => p3, P4 => p4, P5 => p5,
            P6 => p6, P7 => p7, P8 => p8,
            FILTER_SEL => FILTER_SEL,
            PIXEL_OUT => PIXEL_OUT,
            VALID_OUT => VALID_OUT
        );
    
end top_filter_arch;
