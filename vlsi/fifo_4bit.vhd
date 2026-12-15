
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;


entity fifo is
    Port ( clk,rst,enw,enr : in  STD_LOGIC;
           datain : in  STD_LOGIC_VECTOR (3 downto 0);
           dataout : out  STD_LOGIC_VECTOR (3 downto 0);
           full,empty : out  STD_LOGIC);
end fifo;

architecture Behavioral of fifo is
type memory_type is array (0 to 7) of std_logic_vector(3 downto 0);
signal memory : memory_type;
signal writeptr,readptr:std_logic_vector(3 downto 0):="0000";

begin

	process(clk)
	 begin
		if (clk='1' and clk'event and enw='1' and enr='0')then 
			memory(conv_integer(writeptr))<=datain;
			writeptr<=writeptr+'1';
		end if;
		if (clk='1' and clk'event and enw='0' and enr='1')then 
			dataout<=memory(conv_integer(readptr));
			readptr<=readptr+'1';
		end if;
		if(readptr="1000")then
			empty<='1';
		else
			empty<='0';
		end if;
		if(writeptr="1000")then
			full<='1';
		else
			full<='0';
		end if;
	end process; 

end Behavioral;



--test bench
LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
ENTITY testbench IS
END testbench;
ARCHITECTURE behavior OF testbench IS 
    COMPONENT fifo
    PORT(
         clk : IN  std_logic;
         rst : IN  std_logic;
         enw : IN  std_logic;
         enr : IN  std_logic;
         datain : IN  std_logic_vector(3 downto 0);
         dataout : OUT  std_logic_vector(3 downto 0);
         full : OUT  std_logic;
         empty : OUT  std_logic
        );
    END COMPONENT;
   signal clk : std_logic := '0';
   signal rst : std_logic := '0';
   signal enw : std_logic := '0';
   signal enr : std_logic := '0';
   signal datain : std_logic_vector(3 downto 0) := (others => '0');
   signal dataout : std_logic_vector(3 downto 0);
   signal full : std_logic;
   signal empty : std_logic;
   constant clk_period : time := 10 ns;
BEGIN
   uut: fifo PORT MAP (
          clk => clk,
          rst => rst,
          enw => enw,
          enr => enr,
          datain => datain,
          dataout => dataout,
          full => full,
          empty => empty
        );
   clk_process :process
   begin
		clk <= '1';
		wait for clk_period/2;
		clk <= '0';
		wait for clk_period/2;
   end process;
   stim_proc: process
   begin	
		enw<='1';
		enr<='0';
		datain<="0001";
      wait for 10 ns;
		datain<="0010";
      wait for 10 ns;
		datain<="0011";
      wait for 10 ns;
		datain<="0100";
      wait for 10 ns;
		datain<="0101";
      wait for 10 ns;
		datain<="0110";
      wait for 10 ns;
		datain<="0111";
      wait for 10 ns;
		datain<="1000";
      wait for 10 ns;
		enw<='0';
		enr<='1';
		wait for 80 ns; 
   end process;
END;