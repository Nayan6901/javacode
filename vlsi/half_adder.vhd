library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity half_adder is
    Port (
        a     : in  STD_LOGIC;
        b     : in  STD_LOGIC;
        sum   : out STD_LOGIC;
        carry : out STD_LOGIC
    );
end half_adder;

architecture Behavioral of half_adder is
begin
    sum   <= a xor b;
    carry <= a and b;
end Behavioral;

-- Test bench code
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity half_adder_tb is
end half_adder_tb;

architecture Test of half_adder_tb is
    signal a     : STD_LOGIC := '0';
    signal b     : STD_LOGIC := '0';
    signal sum   : STD_LOGIC;
    signal carry : STD_LOGIC;
begin
    uut: entity work.half_adder
        port map (a => a, b => b, sum => sum, carry => carry);

    stimulus: process
    begin
        a <= '0'; b <= '0';
        wait for 1 ns;
        assert sum = '0' and carry = '0'
            report "Half adder failed for inputs 00" severity failure;

        a <= '0'; b <= '1';
        wait for 1 ns;
        assert sum = '1' and carry = '0'
            report "Half adder failed for inputs 01" severity failure;

        a <= '1'; b <= '0';
        wait for 1 ns;
        assert sum = '1' and carry = '0'
            report "Half adder failed for inputs 10" severity failure;

        a <= '1'; b <= '1';
        wait for 1 ns;
        assert sum = '0' and carry = '1'
            report "Half adder failed for inputs 11" severity failure;

        report "Half adder test bench passed" severity note;
        wait;
    end process;
end Test;
