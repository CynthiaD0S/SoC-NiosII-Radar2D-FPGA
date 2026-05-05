-- Testbench for servomoteur (Avalon write-only)
-- - Generates 50 MHz clock
-- - Applies reset_n
-- - Performs a few Avalon write transactions (chipselect + write_n + writedata)
-- - Observes PWM "commande"
--
-- How to use:
-- 1) Compile servomoteur.vhd + this tb
-- 2) Run simulation ~100 ms to see several PWM periods
-- 3) Optionally add wave: clk reset_n chipselect write_n writedata commande

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_servomoteur is
end entity;

architecture sim of tb_servomoteur is
  -- Clock parameters
  constant CLK_PERIOD : time := 20 ns; -- 50 MHz

  -- DUT signals
  signal clk        : std_logic := '0';
  signal reset_n    : std_logic := '0';
  signal commande   : std_logic;

  signal chipselect : std_logic := '0';
  signal write_n    : std_logic := '1';
  signal writedata  : std_logic_vector(31 downto 0) := (others => '0');

  -- helper procedure to do one Avalon write
  procedure avalon_write(signal cs  : out std_logic;
                         signal wn  : out std_logic;
                         signal wd  : out std_logic_vector(31 downto 0);
                         constant v : in  std_logic_vector(7 downto 0)) is
  begin
    -- setup data
    wd <= (others => '0');
    wd(7 downto 0) <= v;

    -- assert write for 1 clock
    cs <= '1';
    wn <= '0';
    wait until rising_edge(clk);

    -- deassert
    cs <= '0';
    wn <= '1';
    wait until rising_edge(clk);
  end procedure;

begin
  ---------------------------------------------------------------------------
  -- Instantiate DUT
  ---------------------------------------------------------------------------
  dut: entity work.servomoteur
    port map (
      clk        => clk,
      reset_n    => reset_n,
      commande   => commande,
      chipselect => chipselect,
      write_n    => write_n,
      writedata  => writedata
    );

  ---------------------------------------------------------------------------
  -- 50 MHz clock
  ---------------------------------------------------------------------------
  clk <= not clk after CLK_PERIOD/2;

  ---------------------------------------------------------------------------
  -- Stimulus
  ---------------------------------------------------------------------------
  stim: process
  begin
    -- reset for a few cycles
    reset_n <= '0';
    chipselect <= '0';
    write_n <= '1';
    writedata <= (others => '0');
    wait for 200 ns;
    wait until rising_edge(clk);
    reset_n <= '1';
    wait until rising_edge(clk);

    -- Write some angle values (0..255)
    -- Expect PWM pulse width to increase as value increases
    avalon_write(chipselect, write_n, writedata, x"00"); -- min pulse (~0.5ms)
    wait for 25 ms; -- observe a few PWM periods

    avalon_write(chipselect, write_n, writedata, x"80"); -- mid (~128)
    wait for 25 ms;

    avalon_write(chipselect, write_n, writedata, x"FF"); -- max (~2.5ms)
    wait for 25 ms;

    avalon_write(chipselect, write_n, writedata, x"40"); -- smaller again
    wait for 25 ms;

    -- end simulation
    assert false report "End of simulation" severity failure;
  end process;

  ---------------------------------------------------------------------------
  -- Optional: simple checker to measure high-time in cycles for each period
  -- (Not required, but useful)
  ---------------------------------------------------------------------------
  measure: process
    variable high_cnt  : integer := 0;
    variable last_cmd  : std_logic := '0';
    variable measuring : boolean := false;
  begin
    wait until rising_edge(clk);

    -- Count high cycles between rising and falling edges of commande
    if (last_cmd = '0') and (commande = '1') then
      -- rising edge -> start counting
      high_cnt := 0;
      measuring := true;
    elsif measuring then
      if commande = '1' then
        high_cnt := high_cnt + 1;
      else
        -- falling edge -> report
        measuring := false;
        report "PWM HIGH width (cycles @50MHz) = " & integer'image(high_cnt);
      end if;
    end if;

    last_cmd := commande;
  end process;

end architecture;
