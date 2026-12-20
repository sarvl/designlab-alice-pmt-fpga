LIBRARY ieee;
LIBRARY std;

USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;
USE std.env.finish;

ENTITY tld IS
END ENTITY tld;

ARCHITECTURE arch OF tld IS
	COMPONENT trigger IS
		PORT(
			i_clk   : IN std_ulogic;
			i_nres  : IN std_ulogic;

			o_hit   : OUT std_ulogic;

			i_input          : IN unsigned(31 DOWNTO 0);	
			i_tick_count_we  : IN std_ulogic;
			i_tick_offset_we : IN std_ulogic;
			i_start          : IN std_ulogic);
	END COMPONENT trigger;

	SIGNAL nres, clk : std_ulogic;
	SIGNAL tc_we, to_we : std_ulogic;
	SIGNAL tc_we_2, to_we_2: std_ulogic;
	SIGNAL start : std_ulogic;
	SIGNAL input : unsigned(31 DOWNTO 0);

	CONSTANT cycle     : real := 25.0E-9;
BEGIN
	u_cnter: trigger
		PORT MAP(
			i_nres           => nres,
			i_clk            => clk,
			o_hit            => OPEN,
			i_input          => input,
			i_start          => start,
			i_tick_count_we  => tc_we,
			i_tick_offset_we => to_we);

	u_cnter2: trigger
		PORT MAP(
			i_nres           => nres,
			i_clk            => clk,
			o_hit            => OPEN,
			i_input          => input,
			i_start          => start,
			i_tick_count_we  => tc_we_2,
			i_tick_offset_we => to_we_2);

--single test
--	PROCESS IS
--		PROCEDURE clk_cycle(CONSTANT n : natural := 1) IS 
--		BEGIN
--			FOR ii IN 1 TO n LOOP
--				clk <= '0';
--				WAIT FOR cycle / 2.0 * 1000 MS;
--				clk <= '1';
--				WAIT FOR cycle / 2.0 * 1000 MS;
--			END LOOP;
--		END PROCEDURE;
--	BEGIN
--		nres <= '0';
--		input <= to_unsigned(0, 32);
--		tc_we <= '0';
--		to_we <= '0';
--		start <= '0';
--		
--		clk_cycle(3);
--
--		nres <= '1';
--
--		clk_cycle(1);
--		input <= to_unsigned(10, 32);
--		tc_we <= '1';
--		to_we <= '0';
--		start <= '1';
--		clk_cycle(1);
--		tc_we <= '0';
--		to_we <= '0';
--		start <= '0';
--
--		clk_cycle(25);
--		input <= to_unsigned(5, 32);
--		tc_we <= '0';
--		to_we <= '1';
--		clk_cycle(1);
--		tc_we <= '0';
--		to_we <= '0';
--
--		clk_cycle(25);
--		input <= to_unsigned(3, 32);
--		tc_we <= '1';
--		to_we <= '1';
--		clk_cycle(1);
--		tc_we <= '0';
--		to_we <= '0';
--
--		clk_cycle(25);
--		input <= to_unsigned(5, 32);
--		tc_we <= '1';
--		to_we <= '1';
--		clk_cycle(1);
--		tc_we <= '0';
--		to_we <= '0';
--
--		clk_cycle(25);
--		input <= to_unsigned(5, 32);
--		tc_we <= '1';
--		to_we <= '1';
--		clk_cycle(1);
--		tc_we <= '0';
--		to_we <= '0';
--
--		clk_cycle(25);
--		input <= to_unsigned(10, 32);
--		tc_we <= '0';
--		to_we <= '1';
--		clk_cycle(1);
--		tc_we <= '0';
--		to_we <= '0';
--
--		clk_cycle(25);
--		input <= to_unsigned(4, 32);
--		tc_we <= '0';
--		to_we <= '1';
--		start <= '1';
--		clk_cycle(1);
--		tc_we <= '0';
--		to_we <= '0';
--		start <= '0';
--		clk_cycle(25);
--
--		finish;
--		WAIT;
--	END PROCESS;

--double test
	PROCESS IS
		PROCEDURE clk_cycle(CONSTANT n : natural := 1) IS 
		BEGIN
			FOR ii IN 1 TO n LOOP
				clk <= '0';
				WAIT FOR cycle / 2.0 * 1000 MS;
				clk <= '1';
				WAIT FOR cycle / 2.0 * 1000 MS;
			END LOOP;
		END PROCEDURE;
	BEGIN
		nres <= '0';
		input <= to_unsigned(0, 32);
		tc_we   <= '0';
		to_we   <= '0';
		tc_we_2 <= '0';
		to_we_2 <= '0';
		start <= '0';
		
		clk_cycle(3);

		nres <= '1';

		clk_cycle(1);
		input <= to_unsigned(10, 32);
		tc_we   <= '1';
		tc_we_2 <= '1';
		to_we   <= '0';
		to_we_2 <= '0';
		clk_cycle(1);
		tc_we   <= '0';
		to_we   <= '0';
		tc_we_2 <= '0';
		to_we_2 <= '0';

		clk_cycle(1);
		input <= to_unsigned(0, 32);
		tc_we   <= '0';
		tc_we_2 <= '0';
		to_we   <= '1';
		to_we_2 <= '0';
		clk_cycle(1);
		tc_we   <= '0';
		to_we   <= '0';
		tc_we_2 <= '0';
		to_we_2 <= '0';

		clk_cycle(1);
		input <= to_unsigned(3, 32);
		tc_we   <= '0';
		tc_we_2 <= '0';
		to_we   <= '0';
		to_we_2 <= '1';
		clk_cycle(1);
		tc_we   <= '0';
		to_we   <= '0';
		tc_we_2 <= '0';
		to_we_2 <= '0';

		clk_cycle(1);
		start <= '1';
		clk_cycle(1);
		start <= '0';

		clk_cycle(25);

		finish;
		WAIT;
	END PROCESS;

END ARCHITECTURE arch;
