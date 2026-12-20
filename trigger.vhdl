LIBRARY ieee;

USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.all;

ENTITY trigger IS
	PORT(
		i_clk   : IN std_ulogic;
		i_nres  : IN std_ulogic;

		o_hit   : OUT std_ulogic;

		i_input          : IN unsigned(31 DOWNTO 0);	
		i_tick_count_we  : IN std_ulogic;
		i_tick_offset_we : IN std_ulogic;
		i_start          : IN std_ulogic);
END ENTITY trigger;

ARCHITECTURE arch OF trigger IS
	SIGNAL tick_count  : unsigned(31 DOWNTO 0);
	SIGNAL tick_offset : unsigned(31 DOWNTO 0);

	SIGNAL count  : unsigned(31 DOWNTO 0);
	SIGNAL offset : unsigned(31 DOWNTO 0);
BEGIN
	/*
		requirements:
			counter != 0
	*/

	/*
		The counter has count which determines the frequency
		Each tick the counter goes down
		if it reaches 0 then
			1. the counter is reset to tick_count
			2. the offset is set to tick_offset
		
		Offset determines how delayed an event is from frequency basis
		Each cycle, the offset goes down 
		when it reaches 0 
			1. the o_hit is set to 1
		If offset is 0 then the offset mechanism is disabled

		Note that the offset never resets on its own
		This is never a problem, consider 3 cases 
			1. offset > counter 
				before offset reaches 0, the counter reaches 0 so offset is reset
				hit is effectively disabled
			2. offset = counter 
				they both reach 0 at the same time
				effectively making offset = 0 but skipping first tick
			3. offset < counter
				the offset reaches 0 and then loops back to all ones
				so the offset will not reach 0 before counter, regardless of counter setting
	*/
	o_hit <= '1' WHEN tick_offset  = 0 AND count  = 0
	    ELSE '1' WHEN tick_offset /= 0 AND offset = 0
	    ELSE '0';

	
	PROCESS(i_clk) IS 
	BEGIN
		IF rising_edge(i_clk) THEN 
			IF NOT i_nres THEN
				tick_count  <= (OTHERS => '0');
				tick_offset <= (OTHERS => '1');

				count  <= (OTHERS => '0');
				offset <= (OTHERS => '1');
			ELSE
				IF i_tick_count_we THEN
					tick_count <= i_input;
				END IF;

				IF i_tick_offset_we THEN
					tick_offset <= i_input;
				END IF;

				IF i_start THEN
					IF i_tick_count_we THEN
						count  <= i_input - 1;
					ELSE
						count <= tick_count - 1;
					END IF;

					offset <= (OTHERS => '1');
				ELSIF count = 0 THEN
					count <= tick_count - 1;
					offset <= tick_offset - 1;
				ELSE
					count <= count - 1;
					offset <= offset - 1;
				END IF;
			END IF;
		END IF;
	END PROCESS;
END ARCHITECTURE;
