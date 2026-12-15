library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.finish;
use std.textio.all;
use ieee.std_logic_textio.all;

entity ram_512x32_m_tb is
end ram_512x32_m_tb;

architecture tb of ram_512x32_m_tb is

    constant PERIODO : time := 10 ns;
    -- Ajustar la ruta si el testbench corre desde otra carpeta (ej. ../src/ram\_512x32\_m\_contenido.txt)
    constant nombre_archivo_ini : string := "../src/ram_512x32_m_contenido.txt";
    signal clk: std_logic;
    signal hab_esc : std_logic;
    signal mascara : std_logic_vector(3 downto 0);
    signal dir : std_logic_vector(8 downto 0);
    signal dato_ent : std_logic_vector(31 downto 0);
    signal dato_sal : std_logic_vector(31 downto 0);
begin

  dut : entity work.ram_512x32_m
  generic map ( 
    nombre_archivo_ini => nombre_archivo_ini 
  )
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
    -- 1 Verificar lectura de posición 0 desde el archivo de inicialización
    dir <= "000000000"; --Posición 0 (línea 1: ec29f3e3)
    hab_esc <= '0';
    mascara <= "1111";
    dato_ent <= (others => '1'); -- Evitar valores 'U'
    wait until rising_edge(clk);
    wait for PERIODO/4;
    assert dato_sal = x"ec29f3e3" 
      report "Error: Se esperaba ec29f3e3 en la posición 0, se obtuvo " & to_hstring(dato_sal) severity note;
        

    -- 2 Leer y verificar posición 5 (línea 6: 47326b67)
    dir <= "000000101"; --posicion 5
    wait for PERIODO;
    assert dato_sal = x"47326b67" 
      report "Error: Se esperaba 47326b67 en la posición 5, se obtuvo " & to_hstring(dato_sal) severity note;
        
    -- 3 Máscara totalmente deshabilitada ("1111"): no debe modificarse nada
    dir <= "000000000"; 
    hab_esc <= '1';
    mascara <= "1111";
    wait for PERIODO;
    hab_esc <= '0';
    wait for PERIODO;        
    assert dato_sal = x"ec29f3e3" 
      report "Error: No debio modificarse nada con mascara 1111" severity note;
        
        
    -- 4 Modificar solo Byte 3 (bits 31..24) escribiendo AA -&gt; esperado: AA29f3e3
    dir <= "000000000"; 
    dato_ent <= x"AA000000"; 
    hab_esc <= '1';
    mascara <= "0111";--Solo byte 3 habilitado (activo en 0)
    wait for PERIODO;
    hab_esc <= '0';
    wait for PERIODO;        
    assert dato_sal = x"AA29f3e3" 
      report "Error: Se esperaba AA29f3e3 tras escribir byte 3, se obtuvo " & to_hstring(dato_sal) severity note;
        
        
    -- 5 Modificar solo Byte 0 (bits 7..0) escribiendo BB -&gt; esperado: AA29f3BB
    dir <= "000000000"; 
    dato_ent <= x"000000BB"; 
    hab_esc <= '1';
    mascara <= "1110";--Solo byte 0 habilitado
    wait for PERIODO;
    hab_esc <= '0';
    wait for PERIODO;        
    assert dato_sal = x"AA29f3BB" 
    report "Error: Se esperaba AA29f3BB tras escribir byte 0, se obtuvo " & to_hstring(dato_sal) severity note;
        
    -- 6 Habilitar todos los bytes ("0000") y restaurar el valor original
    dir <= "000000000"; 
    dato_ent <= x"ec29f3e3"; 
    hab_esc <= '1';
    mascara <= "0000";--Todos los bytes habilitados
    wait for PERIODO;
    hab_esc <= '0';
    wait for PERIODO;        
    assert dato_sal = x"ec29f3e3" 
      report "Error: Se esperaba ec29f3e3" severity note;
    wait for PERIODO;
    finish;
  end process;

end architecture tb;