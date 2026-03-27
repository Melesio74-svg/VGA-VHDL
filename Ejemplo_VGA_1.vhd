library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.std_logic_arith.all;
use IEEE.std_logic_unsigned.all;

entity Ejemplo_VGA_1 is
   port(
      RST : in  std_logic;                    	 -- Reset maestro
      CLK : in  std_logic;                    	 -- Reloj maestro
      VS  : out std_logic;                    	 -- Sincronia vertical
      HS  : out std_logic;                    	 -- Sincronia horizontal
      Rout   : out std_logic_vector(7 downto 0); -- Red
      Gout   : out std_logic_vector(7 downto 0); -- Green
      Bout   : out std_logic_vector(7 downto 0); -- Blue
      VGA_CLOCK: out std_logic;
      VGA_SYNC: out std_logic;
      VGA_BLANK: out std_logic
   );
end Ejemplo_VGA_1;

architecture Prueba of Ejemplo_VGA_1 is

-- Sincronizador VGA
component Sincronizador_VGA
   port(
      RST : in  std_logic;                    -- Reset maestro
      CLK : in  std_logic;                    -- Reloj maestro
      VS  : out std_logic;                    -- Sincronia vertical
      HS  : out std_logic;                    -- Sincronia horizontal
      VAD : out std_logic_vector(8 downto 0); -- Direccion vertical
      HAD : out std_logic_vector(9 downto 0); -- Direccion horizontal
      EDS : out std_logic                     -- Habilitacion pixel
   );
	
	
end component;

-- Habilitacion de pixel
signal EDS, SRST0, qpclk25, qnclk25: std_logic;

-- Direccion de pixel 
signal VAD: std_logic_vector(8 downto 0);
signal HAD: std_logic_vector(9 downto 0);    

-- Seï¿½al para controlar el color
signal color_sel : std_logic_vector(1 downto 0);

begin
    SRST0 <= not(RST);

    -- Sincronizador VGA
    DUT_01: Sincronizador_VGA port map(SRST0, CLK, VS, HS, VAD, HAD, EDS);

    -- Proceso para el dibujo
    Dibujo : process(HAD, VAD, EDS)
    begin
        if EDS = '1' then
            -- Por defecto: fondo verde
            color_sel <= "01";
            
            -- Primer ojo
            if (unsigned(HAD) >= 120 and unsigned(HAD) <= 280) and 
               (unsigned(VAD) >= 80 and unsigned(VAD) <= 200) then
                color_sel <= "00"; -- Negro
                
            -- Segundo ojo
            elsif (unsigned(HAD) >= 440 and unsigned(HAD) <= 600) and 
                  (unsigned(VAD) >= 80 and unsigned(VAD) <= 200) then
                color_sel <= "00"; -- Negro
                
            -- Parte de arriba de la boca
            elsif (unsigned(HAD) >= 280 and unsigned(HAD) <= 440) and 
                  (unsigned(VAD) >= 200 and unsigned(VAD) <= 360) then
                color_sel <= "00"; -- Negro
                
            -- Parte de abajo a la izquierda
            elsif (unsigned(HAD) >= 120 and unsigned(HAD) <= 280) and 
                  (unsigned(VAD) >= 280 and unsigned(VAD) <= 480) then
                color_sel <= "00"; -- Negro
                
            -- Parte de abajo a la derecha
            elsif (unsigned(HAD) >= 440 and unsigned(HAD) <= 600) and 
                  (unsigned(VAD) >= 280 and unsigned(VAD) <= 480) then
                color_sel <= "00"; -- Negro
            end if;
        else
            color_sel <= "10"; -- Blanco fuera del ï¿½rea visible (opcional)
        end if;
    end process Dibujo;

    -- Proceso para los colores
    Colores: process(color_sel, EDS)
    begin
        if EDS = '1' then
            case color_sel is
                -- Negro
                when "00" => 
                    Rout <= (others => '0');
                    Gout <= (others => '0');
                    Bout <= (others => '0');
                    
                -- Verde
                when "01" => 
                    Rout <= (others => '0');
                    Gout <= (others => '1');
                    Bout <= (others => '0');
                    
                -- Blanco
                when others => 
                    Rout <= (others => '1');
                    Gout <= (others => '1');
                    Bout <= (others => '1');
            end case;
        else
            Rout <= (others => '0');
            Gout <= (others => '0');
            Bout <= (others => '0');
        end if;
    end process Colores;

    -- VGA control
    VGA_SYNC <= '0';
    VGA_BLANK <= '1';
    VGA_CLOCK <= qpclk25;

	--VGA Clock
	qnclk25<=not(qpclk25);
	secuencial:process(RST,CLK)
	begin
	if (RST='0') then
		qpclk25<='0';
	elsif (CLK'event and CLK='1') then
		qpclk25<=qnclk25;
	end if;
	end process;
end Prueba;