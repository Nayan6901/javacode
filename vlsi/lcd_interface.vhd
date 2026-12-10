library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity LCD_Interface is
    generic (
        CLK_HZ : positive := 50_000_000
    );
    Port (
        clk  : in  STD_LOGIC;
        reset: in  STD_LOGIC;
        RS   : out STD_LOGIC;
        EN   : out STD_LOGIC;
        data : out STD_LOGIC_VECTOR(7 downto 0)
    );
end LCD_Interface;

architecture Behavioral of LCD_Interface is
    constant POWER_UP_CYCLES : positive := (CLK_HZ / 1000) * 20;
    constant PULSE_CYCLES    : positive := CLK_HZ / 1_000_000;
    constant NORMAL_WAIT     : positive := CLK_HZ / 25_000;
    constant CLEAR_WAIT      : positive := CLK_HZ / 500;

    type state_type is (power_wait, setup_byte, enable_high, hold_enable, byte_wait, done);
    signal state      : state_type := power_wait;
    signal timer      : natural := 0;
    signal byte_index : natural range 0 to 11 := 0;

    function lcd_byte(index : natural) return STD_LOGIC_VECTOR is
    begin
        case index is
            when 0  => return "00111000"; -- Function set
            when 1  => return "00001100"; -- Display on
            when 2  => return "00000001"; -- Clear display
            when 3  => return "10000100"; -- Set DDRAM address
            when 4  => return "01010111"; -- W
            when 5  => return "01000101"; -- E
            when 6  => return "01001100"; -- L
            when 7  => return "00101101"; -- -
            when 8  => return "01000011"; -- C
            when 9  => return "01001111"; -- O
            when 10 => return "01001101"; -- M
            when 11 => return "01000101"; -- E
            when others => return "00000000";
        end case;
    end function;
begin
    assert CLK_HZ >= 1_000_000
        report "CLK_HZ must be at least 1 MHz"
        severity failure;

    process(clk, reset)
    begin
        if reset = '1' then
            state <= power_wait;
            timer <= 0;
            byte_index <= 0;
            RS <= '0';
            EN <= '0';
            data <= (others => '0');
        elsif rising_edge(clk) then
            case state is
                when power_wait =>
                    if timer = POWER_UP_CYCLES - 1 then
                        timer <= 0;
                        state <= setup_byte;
                    else
                        timer <= timer + 1;
                    end if;

                when setup_byte =>
                    data <= lcd_byte(byte_index);
                    if byte_index < 4 then
                        RS <= '0';
                    else
                        RS <= '1';
                    end if;
                    EN <= '0';
                    timer <= 0;
                    state <= enable_high;

                when enable_high =>
                    EN <= '1';
                    timer <= 0;
                    state <= hold_enable;

                when hold_enable =>
                    if timer = PULSE_CYCLES - 1 then
                        timer <= 0;
                        EN <= '0';
                        state <= byte_wait;
                    else
                        timer <= timer + 1;
                    end if;

                when byte_wait =>
                    if (byte_index = 2 and timer = CLEAR_WAIT - 1) or
                       (byte_index /= 2 and timer = NORMAL_WAIT - 1) then
                        timer <= 0;
                        if byte_index = 11 then
                            state <= done;
                        else
                            byte_index <= byte_index + 1;
                            state <= setup_byte;
                        end if;
                    else
                        timer <= timer + 1;
                    end if;

                when done =>
                    EN <= '0';
            end case;
        end if;
    end process;
end Behavioral;
