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
