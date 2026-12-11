library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity universal_shift_register is
    Port (
        clk             : in  STD_LOGIC;
        rst             : in  STD_LOGIC;
        shift_mode      : in  STD_LOGIC_VECTOR(1 downto 0);
        serial_in_left  : in  STD_LOGIC;
        serial_in_right : in  STD_LOGIC;
        parallel_in     : in  STD_LOGIC_VECTOR(3 downto 0);
        q               : out STD_LOGIC_VECTOR(3 downto 0);
        serial_out_left : out STD_LOGIC;
        serial_out_right: out STD_LOGIC
    );
end universal_shift_register;

architecture Behavioral of universal_shift_register is
    signal register_value : STD_LOGIC_VECTOR(3 downto 0) := (others => '0');
begin
    q <= register_value;
    serial_out_left <= register_value(3);
    serial_out_right <= register_value(0);

    process(clk, rst)
    begin
        if rst = '1' then
            register_value <= (others => '0');
        elsif rising_edge(clk) then
            case shift_mode is
                when "00" =>
                    null;
                when "01" =>
                    register_value <= serial_in_left & register_value(3 downto 1);
                when "10" =>
                    register_value <= register_value(2 downto 0) & serial_in_right;
                when "11" =>
                    register_value <= parallel_in;
                when others =>
                    register_value <= (others => '0');
            end case;
        end if;
    end process;
end Behavioral;

-- Test bench code
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity universal_shift_register_tb is
end universal_shift_register_tb;

architecture Test of universal_shift_register_tb is
    signal clk              : STD_LOGIC := '0';
    signal rst              : STD_LOGIC := '1';
    signal shift_mode       : STD_LOGIC_VECTOR(1 downto 0) := "00";
    signal serial_in_left   : STD_LOGIC := '0';
    signal serial_in_right  : STD_LOGIC := '0';
    signal parallel_in      : STD_LOGIC_VECTOR(3 downto 0) := (others => '0');
    signal q                : STD_LOGIC_VECTOR(3 downto 0);
    signal serial_out_left  : STD_LOGIC;
    signal serial_out_right : STD_LOGIC;
begin
    clk <= not clk after 5 ns;

    uut: entity work.universal_shift_register
        port map (
            clk => clk,
            rst => rst,
            shift_mode => shift_mode,
            serial_in_left => serial_in_left,
            serial_in_right => serial_in_right,
            parallel_in => parallel_in,
            q => q,
            serial_out_left => serial_out_left,
            serial_out_right => serial_out_right
        );

    stimulus: process
    begin
        wait until rising_edge(clk);
        wait for 1 ns;
        assert q = "0000"
            report "Shift register did not clear during reset" severity failure;

        wait until falling_edge(clk);
        rst <= '0';
        shift_mode <= "11";
        parallel_in <= "1010";
        wait until rising_edge(clk);
        wait for 1 ns;
        assert q = "1010"
            report "Parallel load failed" severity failure;

        wait until falling_edge(clk);
        shift_mode <= "01";
        serial_in_left <= '1';
        wait until rising_edge(clk);
        wait for 1 ns;
        assert q = "1101" and serial_out_left = '1' and serial_out_right = '1'
            report "Shift right failed" severity failure;

        wait until falling_edge(clk);
        shift_mode <= "10";
        serial_in_right <= '0';
        wait until rising_edge(clk);
        wait for 1 ns;
        assert q = "1010"
            report "Shift left failed" severity failure;

        wait until falling_edge(clk);
        shift_mode <= "00";
        wait until rising_edge(clk);
        wait for 1 ns;
        assert q = "1010"
            report "Hold mode changed the register" severity failure;

        report "Universal shift register test bench passed" severity note;
        wait;
    end process;
end Test;
