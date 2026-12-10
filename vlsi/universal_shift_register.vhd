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
