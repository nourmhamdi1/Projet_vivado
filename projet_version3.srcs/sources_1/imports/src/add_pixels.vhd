
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity add_pixels is
    Port (
        A : in STD_LOGIC_VECTOR(7 downto 0);
        B : in STD_LOGIC_VECTOR(7 downto 0);
        S : out STD_LOGIC_VECTOR(8 downto 0)
    );
end add_pixels;

architecture add_pixels_arch of add_pixels is
begin
    -- addition sans signe 
    -- cela permet de gerer le débordement 
    S <= ('0' & A) + ('0' & B);
    

    
end add_pixels_arch;

