LIBRARY ieee;

USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.all;

ENTITY axilite_if IS
	PORT(
		i_clk     : IN    std_ulogic;
		i_nres    : IN    std_ulogic;

		i_awaddr  : IN    std_ulogic_vector(31 DOWNTO 0);
		i_awprot  : IN    std_ulogic_vector( 2 DOWNTO 0);
		i_awvalid : IN    std_ulogic;
		o_awready :   OUT std_ulogic;

		i_araddr  : IN    std_ulogic_vector(31 DOWNTO 0);
		i_arprot  : IN    std_ulogic_vector( 2 DOWNTO 0);
		i_arvalid : IN    std_ulogic;
		o_arready :   OUT std_ulogic;

		i_wdata   : IN    std_ulogic_vector(31 DOWNTO 0);
		i_wstrb   : IN    std_ulogic_vector( 3 DOWNTO 0);
		i_wvalid  : IN    std_ulogic;
		o_wready  :   OUT std_ulogic;

		o_bresp   :   OUT std_ulogic_vector( 1 DOWNTO 0);
		o_bvalid  :   OUT std_ulogic;
		i_bready  : IN    std_ulogic;

		o_rdata   :   OUT std_ulogic_vector(31 DOWNTO 0);
		o_rresp   :   OUT std_ulogic_vector( 1 DOWNTO 0);
		o_rvalid  :   OUT std_ulogic;
		i_rready  : IN    std_ulogic);

END ENTITY axilite_if;

ARCHITECTURE arch OF axilite_if IS
	SIGNAL r0, r1, r2 : unsigned(31 DOWNTO 0);

	SIGNAL awaddr : std_ulogic_vector(31 DOWNTO 0);
BEGIN
	PROCESS(i_clk) IS
	BEGIN
		IF rising_edge(i_clk) THEN
			IF NOT i_nres THEN
				r0 <= (OTHERS => '0');
				r1 <= (OTHERS => '0');
				r2 <= (OTHERS => '0');
				o_wready  <= '0';
				o_bvalid  <= '0';
				o_rvalid  <= '0';

				o_awready <= '1';
				o_arready <= '1';
			ELSE
				r2 <= r0 + r1;

				IF i_bready AND o_bvalid THEN 
					o_bvalid <= '0';
					o_awready <= '1';
				END IF;
					
				IF o_wready AND i_wvalid THEN
					o_wready <= '0';
					o_bvalid <= '1';

					IF awaddr(11 DOWNTO 0) = x"000" THEN
						r0 <= unsigned(i_wdata); 
						o_bresp <= "00";
					ELSIF awaddr(11 DOWNTO 0) = x"004" THEN
						r1 <= unsigned(i_wdata); 
						o_bresp <= "00";
					ELSE
						o_bresp <= "10";
					END IF;
				END IF;

				IF o_awready AND i_awvalid THEN
					awaddr <= i_awaddr;
					o_wready <= '1';
					o_awready <= '0';
				END IF;

				IF i_rready AND o_rvalid THEN
					o_rvalid <= '0';
					o_arready <= '1';
				END IF;

				IF o_arready AND i_arvalid THEN
					o_rvalid <= '1';
					o_arready <= '0';

					IF i_araddr(11 DOWNTO 0) = x"000" THEN
						o_rdata <= std_ulogic_vector(r0); 
						o_rresp <= "00";
					ELSIF i_araddr(11 DOWNTO 0) = x"004" THEN
						o_rdata <= std_ulogic_vector(r1); 
						o_rresp <= "00";
					ELSIF i_araddr(11 DOWNTO 0) = x"008" THEN
						o_rdata <= std_ulogic_vector(r2); 
						o_rresp <= "00";
					ELSE
						o_rdata <= x"0000_0000"; 
						o_rresp <= "10";
					END IF;
				END IF;

			END IF;
		END IF;
	END PROCESS;
END ARCHITECTURE;
