library ieee; 
use ieee.std_logic_1164.all; 

entity deco_hex_7seg is 
    port ( 
        dato_hex : in std_logic_vector(3 downto 0); 
        seg : out std_logic_vector(6 downto 0) -- g f e d c b a 
    ); 
end deco_hex_7seg; 
architecture arch of deco_hex_7seg is 
begin 
    process (dato_hex) 
    begin 
        case dato_hex is 
            -- Segmentos: gfedcba (1 = encendido) 
            when X"0" => seg <= "0111111"; -- 0 
            when X"1" => seg <= "0000110"; -- 1 
            when X"2" => seg <= "1011011"; -- 2 
            when X"3" => seg <= "1001111"; -- 3 
            when X"4" => seg <= "1100110"; -- 4 
            when X"5" => seg <= "1101101"; -- 5 
            when X"6" => seg <= "1111101"; -- 6 
            when X"7" => seg <= "0000111"; -- 7 
            when X"8" => seg <= "1111111"; -- 8 
            when X"9" => seg <= "1101111"; -- 9 
            when X"A" => seg <= "1110111"; -- A 
            when X"B" => seg <= "1111100"; -- b 
            when X"C" => seg <= "0111001"; -- C 
            when X"D" => seg <= "1011110"; -- d 
            when X"E" => seg <= "1111001"; -- E 
            when X"F" => seg <= "1110001"; -- F 
            when others => seg <= "0000000"; 
        end case; 
    end process; 
end arch;