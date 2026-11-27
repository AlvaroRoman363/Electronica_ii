library ieee; 
use ieee.std_logic_1164.all;
entity detector_franco is 
    port ( 
        clk : in std_logic;
        d : in std_logic;
        pulso : out std_logic );

end detector_franco;

architecture moore of detector_franco is 
    type estado_t is (ESPERA_CERO, DETECTADO, ESPERA_UNO); 
    signal estado_act, estado_sig : estado_t := ESPERA_CERO; 
begin 
    process (clk) 
    begin 
        if rising_edge(clk) then 
            estado_act <= estado_sig; 
        end if; 
    end process; 
    process (estado_act, d) 
    begin 
        case estado_act is 
            when ESPERA_CERO => 
                pulso <= '0'; 
                if d = '1' then 
                    estado_sig <= DETECTADO; 
                else 
                    estado_sig <= ESPERA_CERO; 
                end if; 
            when DETECTADO => 
                pulso <= '1'; 
                if d = '1' then 
                    estado_sig <= ESPERA_UNO; 
                else 
                    estado_sig <= ESPERA_CERO; 
                end if; 
            when ESPERA_UNO => 
                pulso <= '0'; 
                if d = '1' then 
                    estado_sig <= ESPERA_UNO; 
                else 
                    estado_sig <= ESPERA_CERO; 
                end if; 
        end case; 
    end process; 
end moore;