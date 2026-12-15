library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;



entity modnc is
		generic(N:integer:=10);
    Port ( clk : in  STD_LOGIC;
           rst : in  STD_LOGIC;
           count : out  STD_LOGIC_VECTOR(3 downto 0));
end modnc;

architecture Behavioral of modnc is
		signal counter_reg:std_logic_vector(3 downto 0):=(others=>'0');
begin

	process(clk,rst)
		begin 
		
			if rst='1' then 
				counter_reg<=(others=>'0');
			elsif rising_edge(clk) then 
				if counter_reg=N-1 then 
					counter_reg<=(others=>'0');
				else
					counter_reg<=counter_reg+1;
				end if;
			end if;
			
	end process;
	
	count   <= counter_reg;


end Behavioral;



-- Test bench code
LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
ENTITY modn_test IS
END modn_test;
ARCHITECTURE behavior OF modn_test IS
    COMPONENT modnc
    generic (N : integer := 10);
    PORT(
         clk   : IN  std_logic;
         rst   : IN  std_logic;
         count : OUT std_logic_vector(3 downto 0)
        );
    END COMPONENT;
   signal clk_tb   : std_logic := '0';
   signal rst_tb   : std_logic := '0';
   signal count_tb : std_logic_vector(3 downto 0);
   constant clk_period : time := 10 ns;
BEGIN
   uut: modnc
      generic map (N => 10)
      PORT MAP (
          clk   => clk_tb,
          rst   => rst_tb,
          count => count_tb
        );
   clk_process: process
   begin
      clk_tb <= '0';
      wait for clk_period/2;
      clk_tb <= '1';
      wait for clk_period/2;
   end process;
   stim_proc: process
   begin
      rst_tb <= '1';
      wait for 20 ns;
      rst_tb <= '0';
      wait for 150 ns;      -- counts 0..9 and wraps
      rst_tb <= '1';        -- reset in the middle
      wait for 20 ns;
      rst_tb <= '0';
      wait for 100 ns;
      wait;                 -- stop stimulus
   end process;
END;
