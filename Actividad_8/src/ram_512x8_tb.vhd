library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.finish;
use std.textio.all;
use ieee.std_logic_textio.all;

entity ram_512x8_tb is
end entity ram_512x8_tb;

architecture tb of ram_512x8_tb is
    constant PERIODO : time := 10 ns;
    constant nombre_archivo_ini : string := "../src/ram_512x8_contenido.txt";
    
    signal clk : std_logic;
    signal we : std_logic;
    signal waddr : std_logic_vector(8 downto 0);
    signal raddr : std_logic_vector(8 downto 0);
    signal din : std_logic_vector(7 downto 0);
    signal dout : std_logic_vector(7 downto 0);

begin
    dut : entity work.ram_512x8
        generic map (
            nombre_archivo_ini => nombre_archivo_ini
        )
        port map (
            clk => clk,
            we => we,
            waddr => waddr,
            raddr => raddr,
            din => din,
            dout => dout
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
        -- 1. Verificar lectura de posiciones inicializadas desde el archivo
        we <= '0';
        din <= x"00";
        waddr <= "000000000";
        raddr <= "000000000"; -- Leer posición 0 (línea 1: ec)
        wait until rising_edge(clk);
        wait for PERIODO/4;
        assert dout = x"ec"
            report "Error: Se esperaba 0xec en pos 0, se obtuvo " & to_hstring(dout) severity note;

        -- Leer posición 2 (línea 3: f3)
        raddr <= "000000010";
        wait for PERIODO;
        assert dout = x"f3"
            report "Error: Se esperaba 0xf3 en pos 2, se obtuvo " & to_hstring(dout) severity note;

        -- 2. Operación de doble puerto simultánea:
        -- Escribir 0xAB en la posición 10 (0x00A) mientras leemos la posición 0
        waddr <= "000001010"; -- Posición 10
        din <= x"AB";
        we <= '1';
        raddr <= "000000000"; -- Al mismo tiempo leemos posición 0
        wait for PERIODO;
        we <= '0';

        -- Verificamos que la lectura en pos 0 no se vio afectada
        assert dout = x"ec"
            report "Error: Posición 0 debió mantenerse en 0xec durante escritura en pos 10" severity note;

        -- 3. Leer la posición 10 para constatar que se guardó 0xAB
        raddr <= "000001010";
        wait for PERIODO;
        assert dout = x"AB"
            report "Error: Se esperaba 0xAB en pos 10, se obtuvo " & to_hstring(dout) severity note;

        wait for PERIODO;
        finish;
    end process;
end architecture tb;