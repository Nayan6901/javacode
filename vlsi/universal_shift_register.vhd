
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;
entity usr is
    Port ( clk,rst : in  STD_LOGIC;
           s : in  STD_LOGIC_VECTOR (3 downto 0);
           m : in  STD_LOGIC_VECTOR (1 downto 0);
           y : out  STD_LOGIC_VECTOR (3 downto 0));
end usr;
architecture Behavioral of usr is
	signal t: std_logic_vector(3 downto 0 );
begin
	process(clk,rst)
		 begin
		 if rst='1' then
			y<= "0000";
			 
		elsif clk'event and clk='1' then
			case m is
			when "00"=>
				t(3)<=s(0);
				t(2)<=t(3);
				t(1)<=t(2);
				t(0)<=t(1);
				y(0)<=t(0);
			when"01" =>
				t(3)<=s(0);
				t(2)<=t(3);
				t(1)<=t(2);
				t(0)<=t(1);
				y<=t;
			when "10" =>
				t<=s;
				y<=t;
			when "11"=>
				t<=s;
				t(2)<=t(3);
				t(1)<=t(2);
				t(0)<=t(1);
				y(3)<=t(0);
			when others =>null;
			end case;
		end if;			
	end process;
end Behavioral;



-- Test bench code
LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
ENTITY hi IS
END hi;
ARCHITECTURE behavior OF hi IS 
    COMPONENT usr
    PORT(
         clk : IN  std_logic;
         rst : IN  std_logic;
         s : IN  std_logic_vector(3 downto 0);
         m : IN  std_logic_vector(1 downto 0);
         y : OUT  std_logic_vector(3 downto 0)
        );
    END COMPONENT;
   signal clk : std_logic := '0';
   signal rst : std_logic := '0';
   signal s : std_logic_vector(3 downto 0) := (others => '0');
   signal m : std_logic_vector(1 downto 0) := (others => '0');
   signal y : std_logic_vector(3 downto 0);
   constant clk_period : time := 10 ns;
BEGIN
   uut: usr PORT MAP (
          clk => clk,
          rst => rst,
          s => s,
          m => m,
          y => y
        );
   clk_process :process
   begin
		clk <= '0';
		wait for clk_period/2;
		clk <= '1';
		wait for clk_period/2;
   end process;
   stim_proc: process
   begin		
         wait for 10 ns;
			rst<='1';
			wait for 10 ns;
			rst<='0';
			m<="00";
			s<="111U";
			wait for 80 ns;
			s<="UUU1";
			wait for 80 ns;
			s<="---0";
			wait for 80 ns;
			m<="01";
			s<="0U0-";
			wait for 80 ns;
			s<="U001";
			wait for 80 ns;
			s<="-110";
			wait for 80 ns;
			m<="10";
			s<="1010";
			wait for 70 ns;
			s<="0U01";
			wait for 70 ns;
			s<="1-00";
			wait for 70 ns;		
			m<="11";
			s<="U000";
			wait for 80 ns;
			s<="1010";
			wait for 80 ns;
			s<="-111";
			wait for 80 ns;
      wait;
   end process;
END;
