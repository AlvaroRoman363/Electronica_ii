library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;

entity alu is
    generic (
        N : natural := 32  -- Ancho parametrizable (32 bits para prueba, 4 bits para la calculadora)
    );
    port (
        a      : in  std_logic_vector(N-1 downto 0);
        b      : in  std_logic_vector(N-1 downto 0);
        fn_sel : in  std_logic_vector(3 downto 0);
        z      : out std_logic;
        y      : out std_logic_vector(N-1 downto 0)
    );
end alu;

architecture arch of alu is
    -- Cantidad de bits requeridos para representar el desplazamiento (para N=32 son 5 bits)
    constant Nd : natural := integer(ceil(log2(real(N))));
    signal y_s  : std_logic_vector(N-1 downto 0);
    signal menor_c2 : std_logic_vector(N-1 downto 0); 
    signal menor_bin : std_logic_vector(N-1 downto 0);

begin
    -- Asignación de la salida principal
    y <= y_s;

    -- Bandera de cero (activo en '1' si todos los bits son cero)
    z <= '1' when unsigned(y_s) = 0 else '0';

    -- Comparaciones Set Less Than (SLT) 
    menor_c2 <= (0 => '1', others => '0') when signed(a) < signed(b) else (others =>'0'); 
    menor_bin <= (0 => '1', others => '0') when unsigned(a) < unsigned(b) else (others => '0');


    -- Multiplexor funcional de la ALU según fn_sel
    with fn_sel select
        y_s <= std_logic_vector(unsigned(a) + unsigned(b))                              when "0000",
               std_logic_vector(unsigned(a) - unsigned(b))                              when "0001",
               std_logic_vector(shift_left(unsigned(a), to_integer(unsigned(b(Nd-1 downto 0))))) when "0010" | "0011",
               menor_c2                                                                when "0100" | "0101",
               menor_bin                                                               when "0110" | "0111",
               a xor b                                                                 when "1000" | "1001",
               std_logic_vector(shift_right(unsigned(a), to_integer(unsigned(b(Nd-1 downto 0))))) when "1010",
               std_logic_vector(shift_right(signed(a), to_integer(unsigned(b(Nd-1 downto 0)))))   when "1011",
               a or b                                                                  when "1100" | "1101",
               a and b                                                                 when others; -- "1110" | "1111"

end arch;
