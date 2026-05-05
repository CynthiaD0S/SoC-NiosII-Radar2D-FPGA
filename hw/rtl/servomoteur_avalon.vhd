library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity servomoteur is
  port (
    clk     : in  std_logic;  -- 50 MHz
    reset_n : in  std_logic;  -- reset actif bas

    -- PWM vers servo
    commande : out std_logic;

    -- Avalon-MM (WRITE ONLY)
    chipselect      : in  std_logic;
    write_n         : in  std_logic;
    writedata       : in  std_logic_vector(31 downto 0)  -- ou 7 downto 0 / 15 downto 0
  );
end entity;

architecture rtl of servomoteur is
  -- 20ms @50MHz -> 1,000,000 cycles
  constant C_PERIOD_CYCLES : integer := 1000000;

  -- 0.5ms -> 25,000 cycles ; 2.5ms -> 125,000 cycles
  constant C_MIN_PULSE     : integer := 25000;
  constant C_MAX_PULSE     : integer := 125000;

  -- (125000 - 25000) / 255 = 392 cycles par cran
  constant C_MULT_COEFF    : integer := 392;

  signal counter     : integer range 0 to C_PERIOD_CYCLES-1 := 0;
  signal pulse_width : integer range 0 to C_MAX_PULSE       := C_MIN_PULSE;

  -- registre écrit via Avalon (angle 0..255)
  signal angle_reg   : std_logic_vector(7 downto 0) := (others => '0');

begin
  ----------------------------------------------------------------------------
  -- Avalon write-only: on capture writedata quand l'IP est sélectionnée
  -- et que write_n = 0
  ----------------------------------------------------------------------------
  process(clk, reset_n)
  begin
    if reset_n = '0' then
      angle_reg <= (others => '0');
    elsif rising_edge(clk) then
      if (chipselect = '1') and (write_n = '0') then
        angle_reg <= writedata(7 downto 0);  -- on prend les 8 bits faibles
      end if;
    end if;
  end process;

  ----------------------------------------------------------------------------
  -- Conversion angle -> largeur d'impulsion (en cycles)
  ----------------------------------------------------------------------------
  pulse_width <= C_MIN_PULSE + (to_integer(unsigned(angle_reg)) * C_MULT_COEFF);

  ----------------------------------------------------------------------------
  -- Génération PWM
  ----------------------------------------------------------------------------
  process(clk, reset_n)
  begin
    if reset_n = '0' then
      counter  <= 0;
      commande <= '0';
    elsif rising_edge(clk) then
      if counter < C_PERIOD_CYCLES-1 then
        counter <= counter + 1;
      else
        counter <= 0;
      end if;

      if counter < pulse_width then
        commande <= '1';
      else
        commande <= '0';
      end if;
    end if;
  end process;

end architecture;
