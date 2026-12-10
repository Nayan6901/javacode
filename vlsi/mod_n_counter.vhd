library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity mod_n_counter is
    generic (
        N : positive := 10
    );
    Port (
        clk   : in  STD_LOGIC;
        rst   : in  STD_LOGIC;
        count : out STD_LOGIC_VECTOR(3 downto 0)
    );
end mod_n_counter;

architecture Behavioral of mod_n_counter is
    signal counter_reg : UNSIGNED(3 downto 0) := (others => '0');
begin
    assert N <= 16
        report "N must be between 1 and 16 for a 4-bit counter"
        severity failure;

    process(clk, rst)
    begin
        if rst = '1' then
            counter_reg <= (others => '0');
        elsif rising_edge(clk) then
            if counter_reg = to_unsigned(N - 1, counter_reg'length) then
                counter_reg <= (others => '0');
            else
                counter_reg <= counter_reg + 1;
            end if;
        end if;
    end process;

    count <= STD_LOGIC_VECTOR(counter_reg);
end Behavioral;
