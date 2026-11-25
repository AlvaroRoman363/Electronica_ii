library ieee; 
use ieee.std_logic_1164.all; 
use std.textio.all; 
use std.env.finish; 

entity alu_tb is 
end alu_tb; 

architecture tb of alu_tb is 
    constant periodo : time := 10 ns; 
    constant N : natural := 32; 
    
    signal a, b, y : std_logic_vector(N-1 downto 0); 
    signal fn_sel : std_logic_vector(3 downto 0); 
    signal z : std_logic; 
begin 
    -- Instanciación de la ALU (DUT) 
    DUT : entity work.alu 
        generic map ( 
            N => N 
        ) 
        port map ( 
            a => a, 
            b => b, 
            fn_sel => fn_sel, 
            z => z, 
            y => y 
        ); 
    -- Proceso de lectura y verificación automática de vectores 
    prueba : process 
        file vectores_prueba : text open read_mode is "vectores_prueba.txt"; 
        variable L : line; 
        variable va, vb, vy : std_logic_vector(N-1 downto 0); 
        variable vsel : std_logic_vector(3 downto 0); 
        variable vz : std_logic; 
        variable espacio : character; 
        variable leido : boolean; 
        variable errores : integer := 0; 
        variable total : integer := 0; 
    begin 
        while not endfile(vectores_prueba) loop 
            readline(vectores_prueba, L);

            -- Lectura de los valores en hexadecimal 
            hread(L, va, leido); 
            if not leido then next; end if; 
            read(L, espacio); 
            
            hread(L, vb, leido); 
            read(L, espacio); 
            
            hread(L, vsel, leido); 
            read(L, espacio); 
            
            hread(L, vy, leido); 
            read(L, espacio); 
            
            read(L, vz, leido); 
            
            -- Aplicar estímulos a la ALU 
            
            a <= va; 
            b <= vb; 
            fn_sel <= vsel;
            
            wait for periodo; 
            
            -- Comparación con la salida esperada 
            assert y = vy 
                report "Error en Y! Esperado: " & to_hstring(vy) & " Obtenido: " & to_hstring(y)
                severity error; 
                
            assert z = vz 
                report "Error en Z! Esperado: " & std_logic'image(vz) & " Obtenido: " & std_logic'image(z) 
                severity error; 
                
            if (y /= vy) or (z /= vz) then 
                errores := errores + 1; 
            end if; 
            total := total + 1; 
        end loop; 
        report "--- SIMULACION COMPLETADA --- Total pruebas: " & integer'image(total) & 
            " | Errores encontrados: " & integer'image(errores) severity note; 
                        
        wait for periodo; 
        finish; 
    end process; 
end tb;