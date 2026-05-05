LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

entity telemetre is
  generic (
    Fclock : positive := 50_000_000  -- 50 MHz
  );
  port (
    CLK       : in  std_logic;
    Reset_n   : in  std_logic;
    Echo      : in  std_logic;
    Trig      : out std_logic;
    distance  : out std_logic_vector(9 downto 0);
 chipselect       : in  std_logic;
  avs_s0_read_n    : in  std_logic;
 avs_s0_readdata  : out std_logic_vector(31 downto 0)
  );
end telemetre;

architecture RTL of telemetre is

  type StateType is (E1, E2, E3, E4, E5, E6, E7);
  signal state : StateType;

  constant P_clk        : time     := (1 sec / Fclock);
  constant divisor10us  : positive := (10 us / P_clk);
  constant timeout_40ms : positive := (40 ms / P_clk)-1;
  constant wait_60ms    : positive := (60 ms / P_clk);

  signal cnt_gen      : integer range 0 to Fclock := 0;
  signal calcul       : integer := 0;

  signal distance_reg : std_logic_vector(9 downto 0) := (others => '0');
  signal readdata_reg : std_logic_vector(31 downto 0) := (others => '0');
  
  signal echo_t :  std_logic := '0';
  signal echo_i :  std_logic := '0';

begin
  distance        <= distance_reg;
  avs_s0_readdata <= readdata_reg;
  process(CLK, Reset_n)
    variable dist_cm_int : integer;
  begin
    if Reset_n = '0' then
      state        <= E1;
      Trig         <= '0';
      cnt_gen      <= 0;
      calcul       <= 0;
      distance_reg <= (others => '0');
		echo_t <= '0';
		echo_i <= '0';

    elsif rising_edge(CLK) then
		echo_i <= Echo;
		echo_t <= echo_i;
      case state is

        when E1 =>
          Trig    <= '0';
          cnt_gen <= 0;
          state   <= E2;

        when E2 =>
          Trig  <= '1';
          state <= E3;

        when E3 =>
          if cnt_gen >= divisor10us then
            Trig    <= '0';
            cnt_gen <= 0;
            state   <= E4;
          else
            cnt_gen <= cnt_gen + 1;
          end if;

        when E4 =>
          if echo_t = '1' then
            cnt_gen <= 0;   
            state   <= E5;

          elsif cnt_gen >= timeout_40ms then
            calcul  <= timeout_40ms;
            cnt_gen <= 0;
            state   <= E6;

          else
            cnt_gen <= cnt_gen + 1;
          end if;

        when E5 =>
			if echo_t = '0' then
				calcul  <= cnt_gen;
				cnt_gen <= 0;
				state   <= E6;
		  elsif cnt_gen >= timeout_40ms then
			calcul  <= timeout_40ms;
			cnt_gen <= 0;
			state   <= E6;
		  else
			cnt_gen <= cnt_gen + 1;
	
          end if;

        when E6 =>
          if calcul >= timeout_40ms then
            dist_cm_int := 1023;
          else
            dist_cm_int := calcul / 2900;
          end if;

          if dist_cm_int < 0 then
            dist_cm_int := 0;
          elsif dist_cm_int > 1023 then
            dist_cm_int := 1023;
          end if;

          distance_reg <= std_logic_vector(to_unsigned(dist_cm_int, 10));

          cnt_gen <= 0;
          state   <= E7;
		  
        when E7 =>
          if (cnt_gen < wait_60ms) or (echo_t = '1') then
            cnt_gen <= cnt_gen + 1;
          else
            state <= E1;
          end if;

      end case;
    end if;
  end process;


  -- Interface Avalon-MM (lecture)
  
	 process(CLK, Reset_n)
	  begin
		if Reset_n = '0' then
		  readdata_reg <= (others => '0');

		elsif rising_edge(CLK) then
		  if (chipselect = '1') and (avs_s0_read_n = '0') then
			readdata_reg <= (others => '0');
			readdata_reg(9 downto 0) <= distance_reg;
		  end if;
		end if;
  end process;

end RTL;
