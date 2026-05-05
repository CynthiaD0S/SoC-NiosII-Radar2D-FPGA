LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

ENTITY tb_telemetre IS
END tb_telemetre;

ARCHITECTURE behavior OF tb_telemetre IS
  constant Period : time := 20 ns; -- 50 MHz

  signal CLK      : std_logic := '0';
  signal Reset_n  : std_logic := '0';
  signal Echo     : std_logic := '0';
  signal Trig     : std_logic;

  signal distance : std_logic_vector(9 downto 0);
  signal Done     : boolean := false;

  -- Avalon (lecture seule)
  signal chipselect      : std_logic := '0';
  signal avs_s0_read_n   : std_logic := '1';
  signal avs_s0_readdata : std_logic_vector(31 downto 0);

BEGIN
  -- Horloge qui s'arrête quand Done est vrai
  CLK <= '0' when Done else not CLK after Period / 2;

  uut: entity work.telemetre
    port map (
      CLK            => CLK,
      Reset_n         => Reset_n,
      Echo            => Echo,
      Trig            => Trig,
      distance        => distance,
      chipselect      => chipselect,
      avs_s0_read_n    => avs_s0_read_n,
      avs_s0_readdata  => avs_s0_readdata
    );

  stimuli: process
    variable dist_read : integer;
  begin
    --------------------------------------------------------------------------
    -- RESET
    --------------------------------------------------------------------------
    Reset_n <= '0';
    Echo <= '0';
    chipselect <= '0';
    avs_s0_read_n <= '1';
    wait for 100 ns;
    Reset_n <= '1';

    -- Echo jamais envoyé (reste à 0) + lecture Avalon

    wait until Trig = '1';
    wait until Trig = '0';

    -- on ne met jamais Echo à 1
    Echo <= '0';

    -- laisser le temps au timeout interne (40 ms + marge)
    wait for 45 ms;

    -- READ AVALON
    chipselect    <= '1';
    avs_s0_read_n <= '0';
    wait until rising_edge(CLK);
    avs_s0_read_n <= '1';
    chipselect    <= '0';
    wait for Period;

    dist_read := to_integer(unsigned(avs_s0_readdata(9 downto 0)));
    report "CAS1 (no echo) Avalon distance_cm=" & integer'image(dist_read);

    -- mesure OK (Echo 500 us après 2 ms) + lecture Avalon
    wait until Trig = '1';
    wait until Trig = '0';

    wait for 2 ms;
    Echo <= '1';
    wait for 500 us;
    Echo <= '0';

    -- laisser le temps au DUT de calculer/mettre à jour le registre
    wait for 2 ms;

    -- READ AVALON (transaction directe)
    chipselect    <= '1';
    avs_s0_read_n <= '0';
    wait until rising_edge(CLK);
    avs_s0_read_n <= '1';
    chipselect    <= '0';
    wait for Period;

    dist_read := to_integer(unsigned(avs_s0_readdata(9 downto 0)));
    report "CAS2 Avalon distance_cm=" & integer'image(dist_read);

	--Echo reste HIGH 40 ms (timeout pas d'obstacle) + lecture Avalon
    wait until Trig = '1';
    wait until Trig = '0';

    wait for 2 ms;
    Echo <= '1';
    wait for 40 ms;
    Echo <= '0';

    wait for 2 ms;

    -- READ AVALON
    chipselect    <= '1';
    avs_s0_read_n <= '0';
    wait until rising_edge(CLK);
    avs_s0_read_n <= '1';
    chipselect    <= '0';
    wait for Period;

    dist_read := to_integer(unsigned(avs_s0_readdata(9 downto 0)));
    report "CAS3 (echo 40ms) Avalon distance_cm=" & integer'image(dist_read);


    -- mesure OK (Echo 1000 us après 2 ms) + lecture Avalon
    wait until Trig = '1';
    wait until Trig = '0';

    wait for 2 ms;
    Echo <= '1';
    wait for 1000 us;
    Echo <= '0';

    wait for 2 ms;

    -- READ AVALON
    chipselect    <= '1';
    avs_s0_read_n <= '0';
    wait until rising_edge(CLK);
    avs_s0_read_n <= '1';
    chipselect    <= '0';
    wait for Period;

    dist_read := to_integer(unsigned(avs_s0_readdata(9 downto 0)));
    report "CAS4 Avalon distance_cm=" & integer'image(dist_read);

    wait for 10 ms;
    Done <= true;
    wait;
  end process;

END behavior;
