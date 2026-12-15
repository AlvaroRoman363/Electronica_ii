library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.finish;
use std.textio.all;
use ieee.std_logic_textio.all;

entity ram_256x16_m_tb is
end ram_256x16_m_tb;

architecture tb of ram_256x16_m_tb is

    constant PERIODO : time := 10 ns;
    constant nombre_archivo_ini : string := "../src/ram_256x16_m_contenido.txt";
    signal clk: std_logic;
    signal hab_esc : std_logic;
    signal mascara : std_logic_vector(1 downto 0);
    signal dir : std_logic_vector(7 downto 0);
    signal dato_ent, dato_sal : std_logic_vector(15 downto 0);

begin

    dut : entity work.ram_256x16_m
    generic map ( nombre_archivo_ini => nombre_archivo_ini )
    port map (
      clk => clk,
      hab_esc => hab_esc,
      mascara => mascara,
      dir => dir,
      dato_ent => dato_ent,
      dato_sal => dato_sal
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
        -- Verificar que la memoria contiene los datos inicializados correctamente desde el archivo
        -- leer y verificar posición 0, línea 1 del archivo de inicialización
        dir <= x"00";
        hab_esc <= '0';
        mascara <= "11";
        dato_ent <= x"ffff"; -- definir para no ver U en la simulación
        wait until rising_edge(clk);
        wait for PERIODO/4;
        assert dato_sal = x"ec29" report "Error: Se esperaba ec29 en la posición 0, se obtuvo " & to_hstring(dato_sal) severity note;
        -- leer y verificar posición 10
        dir <= x"0a"; --direccion 10
        wait for PERIODO;
        assert dato_sal = x"4732" report "Error: Se esperaba 4732 en la posición 10, se obtuvo " & to_hstring(dato_sal) severity note;
        -- Verificar escritura en la memoria
        -- Mascara deshabilitada, no se debe escribir nada
        dir <= x"00";
        hab_esc <= '1';
        mascara <= "11";
        wait for PERIODO;
        hab_esc <= '0';
        wait for PERIODO;
        assert dato_sal = x"ec29" report "Error: Se esperaba ec29 en la posición 0, se obtuvo " & to_hstring(dato_sal) severity note;
        -- Se debería escribir "ff" en el byte superior y dejar el byte inferior intacto
        dir <= x"00";
        hab_esc <= '1';
        mascara <= "01";
        wait for PERIODO;
        hab_esc <= '0';
        wait for PERIODO;
        assert dato_sal = x"ff29" report "Error: Se esperaba ff29 en la posición 0, se obtuvo " & to_hstring(dato_sal) severity note;
        -- Se debería escribir "ff" en el byte inferior y dejar el byte superior intacto
        -- Palabra final esperada: "ffff"
        dir <= x"00";
        hab_esc <= '1';
        mascara <= "10";
        wait for PERIODO;
        hab_esc <= '0';
        wait for PERIODO;
        assert dato_sal = x"ffff" report "Error: Se esperaba ffff en la posición 0, se obtuvo " & to_hstring(dato_sal) severity note;
        -- Máscara habilita ambos bytes de la palabra
        -- Se re-escribe el valor original de la posición 0, "ec29"
        dir <= x"00";
        dato_ent <= x"ec29"; -- definir para no ver U en la simulación
        hab_esc <= '1';
        mascara <= "00";
        wait for PERIODO;
        hab_esc <= '0';
        wait for PERIODO;
        assert dato_sal = x"ec29" report "Error: Se esperaba ec29 en la posición 0, se obtuvo " & to_hstring(dato_sal) severity note;
        wait for PERIODO;
        finish;
    end process;

  end architecture tb;

  --ANOTACIONES DE CLASE
--debo adaptar esto para 32 bit, osea 4 bit por mascara
--debo cambiar porque tengo 1 solo puerto de escritura y 1 de lectura en este codigo, por ejemplo:
--dato_1sal <= ram(i);
--dato_2sal <= ram(i);
--debo tener un tercer puerto de escritura, llamado k por ejemplo
---la direcccion 3 supongo que es la de escritura

