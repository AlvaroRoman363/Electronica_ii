library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.std_logic_textio.all;
use std.textio.all;

entity ram_512x32_m is
  generic (
    constant nombre_archivo_ini : string := ""
  );
  port (
    clk      : in std_logic;
    hab_esc  : in std_logic;
    mascara  : in std_logic_vector(3 downto 0);-- TIENE QUE SER 3 downto 0 (4 bits)
    dir      : in std_logic_vector(8 downto 0);-- TIENE QUE SER 8 downto 0 (9 bits)
    dato_ent : in std_logic_vector(31 downto 0);--31 downto 0 (32 bits)
    dato_sal : out std_logic_vector(31 downto 0)--31 downto 0 (32 bits)
  );
end entity ram_512x32_m;

architecture behavioral of ram_512x32_m is
 
  type ram_type is array (511 downto 0) of std_logic_vector(31 downto 0);

  impure function inicializa_ram return ram_type is
    file archivo_contenido_ram : text;
    variable contenido_ram     : ram_type := (others => (others => '0')); --variable de contenido que guarda la ram
    variable palabra           : std_logic_vector(31 downto 0);
    variable linea_leida       : line;--ñina de texto que voy leyendo
    variable indice_direccion  : integer  := 0;--variable auziliar que me permite ir guardando en la ram
    variable valida            : boolean;--variable booleana
    variable estado            : file_open_status;--variable para ver si se abrio correctamente el archivo
  begin
    if nombre_archivo_ini /= "" then
      file_open(estado, archivo_contenido_ram, nombre_archivo_ini, read_mode);
      if estado = open_ok then
        while not endfile(archivo_contenido_ram) and indice_direccion < 512 loop
          readline(archivo_contenido_ram, linea_leida);
          hread(linea_leida, palabra, valida);-- Lee 32 bits (8 dígitos hexadecimales)
          if valida then
            contenido_ram(indice_direccion) := palabra;
            indice_direccion := indice_direccion + 1;
          else
            report "Error al leer el archivo de inicialización en la línea " & integer'image(indice_direccion + 1) severity note;
          end if;
        end loop;
        file_close(archivo_contenido_ram);
      else
        report "Error al intentar abrir el archivo de inicialización de la memoria: " &  nombre_archivo_ini;
      end if;
    else
      report "No se especificó el nombre del archivo de inicialización de la memoria";
    end if;
    return contenido_ram;
  end function inicializa_ram;

  signal ram : ram_type := inicializa_ram;
  --  signal ram : ram_type := (x"0000", x"00ff",....., x"2543",);

begin

  process(clk)
    variable i: integer; 
  begin
    if rising_edge(clk) then
      i := to_integer(unsigned(dir));
      if hab_esc = '1' then

        -- Byte 3 (bits 31 downto 24)
        if mascara(3) = '0' then
          ram(i)(31 downto 24) <= dato_ent(31 downto 24);
        end if;

        -- Byte 2 (bits 23 downto 16)
        if mascara(2) = '0' then
          ram(i)(23 downto 16) <= dato_ent(23 downto 16);
        end if;

        -- Byte 1 (bits 15 downto 8)
        if mascara(1) = '0' then
          ram(i)(15 downto 8) <= dato_ent(15 downto 8);
        end if;

        if mascara(0) = '0' then
          ram(i)(7 downto 0) <= dato_ent(7 downto 0); 
        end if;

      end if;
      dato_sal <= ram(i);
    end if;
  end process;
  
end architecture behavioral;
