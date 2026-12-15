library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.finish;

entity regfile_32x32_tb is
end entity regfile_32x32_tb;

architecture tb of regfile_32x32_tb is

    constant PERIODO : time := 10 ns;

    signal clk : std_logic;
    signal we : std_logic;
    signal wa : std_logic_vector(4 downto 0);
    signal ra1 : std_logic_vector(4 downto 0);
    signal ra2 : std_logic_vector(4 downto 0);
    signal wd : std_logic_vector(31 downto 0);
    signal rd1 : std_logic_vector(31 downto 0);
    signal rd2 : std_logic_vector(31 downto 0);

begin

    dut : entity work.regfile_32x32
        port map (
            clk => clk,
            we => we,
            wa => wa,
            ra1 => ra1,
            ra2 => ra2,
            wd => wd,
            rd1 => rd1,
            rd2 => rd2
        );

    gen_clk : process
    begin
        clk <= '0';
        wait for PERIODO/2;
        clk <= '1';
        wait for PERIODO/2;
    end process;

    prueba : process
    begin
        -- 1. Intentar escribir en el registro 0 (x0): no debe cambiar nunca su valor 0
        wa <= "00000"; -- x0
        wd <= x"FFFFFFFF";
        we <= '1';
        ra1 <= "00000"; -- Leer x0
        ra2 <= "00000";
        wait for PERIODO;
        we <= '0';
        wait for PERIODO;
        assert rd1 = x"00000000"
            report "Error: El registro x0 debe permanecer siempre en 0" severity note;

        -- 2. Escribir datos de prueba en registros x1 y x2
        -- Escribir en x1 = 0x12345678
        wa <= "00001"; -- x1
        wd <= x"12345678";
        we <= '1';
        wait for PERIODO;

        -- Escribir en x2 = 0x9ABCDEF0
        wa <= "00010"; -- x2
        wd <= x"9ABCDEF0";
        we <= '1';
        wait for PERIODO;
        we <= '0';

        -- 3. Lectura simultánea de dos puertos:
        -- Leer x1 en puerto 1 y x2 en puerto 2 al mismo tiempo
        ra1 <= "00001"; -- x1
        ra2 <= "00010"; -- x2
        wait for PERIODO;
        assert rd1 = x"12345678"
            report "Error: Lectura incorrecta en puerto 1 para x1" severity note;
        assert rd2 = x"9ABCDEF0"
            report "Error: Lectura incorrecta en puerto 2 para x2" severity note;

        -- 4. Escribir en x5 mientras leemos simultáneamente x1 y x2
        wa <= "00101"; -- x5
        wd <= x"CAFEBABE";
        we <= '1';
        ra1 <= "00001"; -- seguimos leyendo x1
        ra2 <= "00010"; -- seguimos leyendo x2
        wait for PERIODO;
        we <= '0';
        assert rd1 = x"12345678"
            report "Error: Lectura en x1 alterada durante escritura en x5" severity note;
        assert rd2 = x"9ABCDEF0"
            report "Error: Lectura en x2 alterada durante escritura en x5" severity note;

        -- 5. Leer x5 en el puerto 1 y x0 en el puerto 2
        ra1 <= "00101"; -- x5
        ra2 <= "00000"; -- x0
        wait for PERIODO;
        assert rd1 = x"CAFEBABE"
            report "Error: Se esperaba 0xCAFEBABE en x5" severity note;
        assert rd2 = x"00000000"
            report "Error: x0 debe ser 0" severity note;

        wait for PERIODO;
        finish;
    end process;

end architecture tb;