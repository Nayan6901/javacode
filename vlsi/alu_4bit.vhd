library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity alu_4bit is
    Port (
        a      : in  STD_LOGIC_VECTOR(3 downto 0);
        b      : in  STD_LOGIC_VECTOR(3 downto 0);
        sel    : in  STD_LOGIC_VECTOR(2 downto 0);
        result : out STD_LOGIC_VECTOR(3 downto 0)
    );
end alu_4bit;

architecture Behavioral of alu_4bit is
begin
    process(a, b, sel)
    begin
        case sel is
            when "000" => result <= a and b;
            when "001" => result <= a or b;
            when "010" => result <= a xor b;
            when "011" => result <= not (a or b);
            when "100" => result <= a xnor b;
            when "101" => result <= a nand b;
            when "110" => result <= std_logic_vector(signed(a) + signed(b));
            when "111" => result <= std_logic_vector(signed(a) - signed(b));
            when others => result <= (others => '0');
        end case;
    end process;
end Behavioral;

-- Test bench code
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity alu_4bit_tb is
end alu_4bit_tb;

architecture Test of alu_4bit_tb is
    signal a      : STD_LOGIC_VECTOR(3 downto 0) := "0101";
    signal b      : STD_LOGIC_VECTOR(3 downto 0) := "0011";
    signal sel    : STD_LOGIC_VECTOR(2 downto 0) := (others => '0');
    signal result : STD_LOGIC_VECTOR(3 downto 0);
begin
    uut: entity work.alu_4bit
        port map (a => a, b => b, sel => sel, result => result);

    stimulus: process
        variable expected : STD_LOGIC_VECTOR(3 downto 0);
    begin
        for i in 0 to 7 loop
            sel <= STD_LOGIC_VECTOR(to_unsigned(i, sel'length));
            case i is
                when 0 => expected := "0001";
                when 1 => expected := "0111";
                when 2 => expected := "0110";
                when 3 => expected := "1000";
                when 4 => expected := "1001";
                when 5 => expected := "1110";
                when 6 => expected := "1000";
                when others => expected := "0010";
            end case;
            wait for 1 ns;
            assert result = expected
                report "ALU operation returned an unexpected result"
                severity failure;
        end loop;
        report "ALU test bench passed" severity note;
        wait;
    end process;
end Test;
