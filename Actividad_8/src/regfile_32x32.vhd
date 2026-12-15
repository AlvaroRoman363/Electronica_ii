library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
entity regfile_32x32 is

    port (
        clk : in std_logic;
        we : in std_logic; -- Habilitación de escritura
        wa : in std_logic_vector(4 downto 0); -- Dirección de escritura (puerto 3: 5 bits -> 32 registros)
        ra1 : in std_logic_vector(4 downto 0); -- Dirección de lectura 1 (puerto 1)
        ra2 : in std_logic_vector(4 downto 0); -- Dirección de lectura 2 (puerto 2)
        wd : in std_logic_vector(31 downto 0); -- Dato de entrada para escribir (32 bits)
        rd1 : out std_logic_vector(31 downto 0); -- Dato leído del puerto 1 (32 bits)
        rd2 : out std_logic_vector(31 downto 0) -- Dato leído del puerto 2 (32 bits)
    );  
end entity regfile_32x32;

architecture behavioral of regfile_32x32 is

    type reg_array is array (0 to 31) of std_logic_vector(31 downto 0);
    signal regs : reg_array := (others => (others => '0'));

begin

    process(clk)
        variable i_wa : integer;
        variable i_ra1 : integer;
        variable i_ra2 : integer;
    begin
        if rising_edge(clk) then
            i_wa := to_integer(unsigned(wa));
            i_ra1 := to_integer(unsigned(ra1));
            i_ra2 := to_integer(unsigned(ra2));

            -- Escritura sincrónica (puerto 3)
            -- En arquitectura RISC-V, el registro x0 está fijado a 0 y no se puede modificar
            if we = '1' and i_wa /= 0 then
                regs(i_wa) <= wd;
            end if;

            -- Lectura sincrónica puerto 1
            if i_ra1 = 0 then
                rd1 <= (others => '0');
            else
                rd1 <= regs(i_ra1);
            end if;

            -- Lectura sincrónica puerto 2
            if i_ra2 = 0 then
                rd2 <= (others => '0');
            else
                rd2 <= regs(i_ra2);
            end if;
        end if;
    end process;
    
end architecture behavioral;