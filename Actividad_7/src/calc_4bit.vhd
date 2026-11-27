library ieee; 
use ieee.std_logic_1164.all; 
entity calc_4bit is 
    port ( 
        clk : in std_logic; 
        x : in std_logic_vector(7 downto 0); 
        display : out std_logic_vector(7 downto 0) 
    ); 
end calc_4bit; 

architecture arch of calc_4bit is 
    -- Señales de pulsos de flanco 
    signal pulso_a : std_logic; 
    signal pulso_b : std_logic; 
    signal pulso_op : std_logic; 

    -- Registros acumuladores de 4 bits 
    signal reg_a : std_logic_vector(3 downto 0) := (others => '0'); 
    signal reg_b : std_logic_vector(3 downto 0) := (others => '0'); 

    -- Conexiones de la ALU 
    signal alu_y : std_logic_vector(3 downto 0); 
    signal alu_z : std_logic; 

    -- Multiplexor de visualización 
    signal dato_a_ver : std_logic_vector(3 downto 0); 
    signal seg_g_a : std_logic_vector(6 downto 0); 

begin 

    -- Instanciación de detectores de flanco para los botones x(4), x(5) y x(6) 
    det_x4 : entity work.detector_franco 
        port map ( 
            clk => clk, 
            d => x(4), 
            pulso => pulso_a 
        );
         
    det_x5 : entity work.detector_franco 
        port map ( 
            clk => clk, 
            d => x(5), 
            pulso => pulso_b 
        ); 

    det_x6 : entity work.detector_franco
        port map ( 
            clk => clk, 
            d => x(6), 
            pulso => pulso_op 
        ); 

    -- Registros A y B 
    process (clk) 
    begin 
        if rising_edge(clk) then 
            if pulso_a = '1' then 
                reg_a <= x(3 downto 0); 
            elsif pulso_op = '1' then 
                reg_a <= alu_y; 
            end if; 

            if pulso_b = '1' then 
                reg_b <= x(3 downto 0); 
            end if; 
        end if; 
    end process; 

    -- Instanciación de la ALU parametrizada en 4 bits 
    inst_alu : entity work.alu generic map ( N => 4 ) port map ( a => reg_a, b => reg_b, fn_sel => x(3 downto 0), z => alu_z, y => alu_y ); 

    -- Selector de visualización (x(7) = '0' -> muestra A, x(7) = '1' -> muestra B) 
    dato_a_ver <= reg_b when x(7) = '1' else reg_a; 

    -- Decodificador 7 segmentos 
    deco : entity work.deco_hex_7seg port map ( dato_hex => dato_a_ver, seg => seg_g_a ); 

    -- Salida al display: segmentos en display(6 downto 0) y punto decimal con bandera Z en display(7) 
    display(6 downto 0) <= seg_g_a; 
    display(7) <= alu_z; 

end arch;