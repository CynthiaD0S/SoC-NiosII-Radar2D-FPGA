library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity DE10_lite_top is
port (
  -- Clock
  CLOCK_50 : in  std_logic;

  -- Keys / Switches
  KEY      : in  std_logic_vector(1 downto 0);  -- KEY1..KEY0 (actif bas)
  SW       : in  std_logic_vector(9 downto 0);  -- SW9..SW0

  -- LEDs (LEDR)
  LED      : out std_logic_vector(9 downto 0);  -- LEDR9..LEDR0

  -- 7-seg (actif bas, 7 bits : g..a)
  HEX0     : out std_logic_vector(6 downto 0);
  HEX1     : out std_logic_vector(6 downto 0);
  HEX2     : out std_logic_vector(6 downto 0);
  HEX3     : out std_logic_vector(6 downto 0);
  HEX4     : out std_logic_vector(6 downto 0);
  HEX5     : out std_logic_vector(6 downto 0);

  GPIO     : inout std_logic_vector(35 downto 0)
);
end entity;

architecture rtl of DE10_lite_top is

  component tp1 is
    port (
      clk_clk             : in  std_logic := 'X';
      reset_reset_n       : in  std_logic := 'X';

      pwm_led_output      : out std_logic;

      leds_export         : out std_logic_vector(9 downto 0);
      switches_export     : in  std_logic_vector(9 downto 0) := (others => 'X');
      buttons_export      : in  std_logic_vector(1 downto 0) := (others => 'X');

      hex_out_hex0        : out std_logic_vector(6 downto 0);
      hex_out_hex1        : out std_logic_vector(6 downto 0);
      hex_out_hex2        : out std_logic_vector(6 downto 0);
      hex_out_hex3        : out std_logic_vector(6 downto 0);
      hex_out_hex4        : out std_logic_vector(6 downto 0);
      hex_out_hex5        : out std_logic_vector(6 downto 0);

      -- Télémètre depuis le SoC
      telemetre_dist      : out std_logic_vector(9 downto 0);
      telemetre_echo      : in  std_logic := 'X';
      telemetre_trig      : out std_logic;
		
		--servomoteur
		servomoteur_commande : out std_logic 
    );
  end component;

  signal reset_n : std_logic;

  -- Signaux télémètre internes
  signal telemetre_dist_s : std_logic_vector(9 downto 0);
  signal telemetre_echo_s : std_logic;
  signal telemetre_trig_s : std_logic;
  
  signal servo_cmd : std_logic;

begin

  reset_n <= KEY(0);

  GPIO(1) <= telemetre_trig_s;

  telemetre_echo_s <= GPIO(3);

  LED <= telemetre_dist_s;
  
  GPIO (0) <= servo_cmd ;

 
  u0 : tp1
    port map (
      clk_clk             => CLOCK_50,
      reset_reset_n       => reset_n,
      leds_export         => open,

      pwm_led_output      => open,

      switches_export     => SW,
      buttons_export      => KEY,

      hex_out_hex0        => HEX0,
      hex_out_hex1        => HEX1,
      hex_out_hex2        => HEX2,
      hex_out_hex3        => HEX3,
      hex_out_hex4        => HEX4,
      hex_out_hex5        => HEX5,

      telemetre_dist      => telemetre_dist_s,
      telemetre_echo      => telemetre_echo_s,
      telemetre_trig      => telemetre_trig_s,
		
		servomoteur_commande =>  servo_cmd
    );

end architecture;
