library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;
entity alu4 is
    Port ( a,b : in  STD_LOGIC_VECTOR (3 downto 0);
           sel : in  STD_LOGIC_VECTOR (2 downto 0);
           op : out  STD_LOGIC_VECTOR (3 downto 0));
end alu4;
architecture Behavioral of alu4 is
begin 
	process(a,b,sel)
		begin 
			case sel is
				when "000"=>op<=a+b;
				when "001"=>op<=a-b;
				when "010"=>op<=a-1;
				when "011"=>op<=b-1;
				when "100"=>op<=a and b;
				when "101"=>op<=a or b;
				when "110"=>op<=a nand b;
				when "111"=>op<=not a;
				when others =>null;
			end case;
		end process;
end Behavioral;

-- Test bench code
LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
ENTITY alutest IS
END alutest;
ARCHITECTURE behavior OF alutest IS 
    COMPONENT alu4
    PORT(
         a : IN  std_logic_vector(3 downto 0);
         b : IN  std_logic_vector(3 downto 0);
         sel : IN  std_logic_vector(2 downto 0);
         op : OUT  std_logic_vector(3 downto 0)
        );
    END COMPONENT;
   signal a : std_logic_vector(3 downto 0) := (others => '0');
   signal b : std_logic_vector(3 downto 0) := (others => '0');
   signal sel : std_logic_vector(2 downto 0) := (others => '0');
   signal op : std_logic_vector(3 downto 0);
BEGIN
   uut: alu4 PORT MAP (
          a => a,
          b => b,
          sel => sel,
          op => op
        );   stim_proc: process
   begin		
			a<="1000";
			b<="0001";
			sel<="000";
         wait for 10 ns;
			sel<="001";
         wait for 10 ns;	
			sel<="010";
         wait for 10 ns;	
			sel<="011";
         wait for 10 ns;	
			sel<="100";
         wait for 10 ns;	
			sel<="101";
         wait for 10 ns;	
			sel<="110";
         wait for 10 ns;	
			sel<="111";
         wait for 10 ns;	
   end process;
END;

