library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.std_logic_textio.all;
use std.textio.all;

entity ram_512x8 is
    generic (
        constant nombre_archivo_ini : string := ""
    );
    port (
        clk : in std_logic;
        we : in std_logic; -- Habilitación de escritura
        waddr : in std_logic_vector(8 downto 0); -- Dirección de escritura (2^9 = 512)
        raddr : in std_logic_vector(8 downto 0); -- Dirección de lectura (2^9 = 512)
        din : in std_logic_vector(7 downto 0); -- Dato de entrada (1 byte)
        dout : out std_logic_vector(7 downto 0) -- Dato de salida (1 byte)
    );

end entity ram_512x8;

architecture behavioral of ram_512x8 is

    type ram_type is array (0 to 511) of std_logic_vector(7 downto 0);
    impure function inicializa_ram return ram_type is
        file archivo_contenido_ram : text;
        variable contenido_ram : ram_type := (others => (others => '0'));
        variable byte_leido : std_logic_vector(7 downto 0);
        variable linea_leida : line;
        variable indice_direccion : integer := 0;
        variable valida : boolean;
        variable estado : file_open_status;
    begin
        if nombre_archivo_ini /= "" then
            file_open(estado, archivo_contenido_ram, nombre_archivo_ini, read_mode);
            if estado = open_ok then
                while not endfile(archivo_contenido_ram) and indice_direccion < 512 loop
                    readline(archivo_contenido_ram, linea_leida);
                    hread(linea_leida, byte_leido, valida); -- Lee 8 bits en hexadecimal (2 caracteres)
                    if valida then
                        contenido_ram(indice_direccion) := byte_leido;
                        indice_direccion := indice_direccion + 1;
                    else
                        report "Error al leer el archivo de inicialización en la línea " & integer'image(indice_direccion + 1) severity note;
                    end if;
                end loop;
                file_close(archivo_contenido_ram);
            else
                report "Error al intentar abrir el archivo de inicialización de la memoria: " & nombre_archivo_ini;
            end if;
        else
            report "No se especificó el nombre del archivo de inicialización de la memoria";
        end if;
        return contenido_ram;
    end function inicializa_ram;
    signal ram : ram_type := inicializa_ram;
begin
 -- Proceso sincrónico único activado por flanco de subida de clk
    process(clk)
    begin
        if rising_edge(clk) then
        -- Operación de escritura sincrónica en el puerto waddr
            if we = '1' then
                ram(to_integer(unsigned(waddr))) <= din;
            end if;

            -- Operación de lectura sincrónica en el puerto raddr
            dout <= ram(to_integer(unsigned(raddr)));
        end if;
    end process;
end architecture behavioral;
