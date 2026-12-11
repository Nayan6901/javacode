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

-- Test bench code
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity LCD_Interface_tb is
end LCD_Interface_tb;

architecture Test of LCD_Interface_tb is
    signal clk   : STD_LOGIC := '0';
    signal reset : STD_LOGIC := '1';
    signal RS    : STD_LOGIC;
    signal EN    : STD_LOGIC;
    signal data  : STD_LOGIC_VECTOR(7 downto 0);
begin
    clk <= not clk after 5 ns;

    uut: entity work.LCD_Interface
        generic map (CLK_HZ => 1_000_000)
        port map (clk => clk, reset => reset, RS => RS, EN => EN, data => data);

    stimulus: process
        variable expected_data : STD_LOGIC_VECTOR(7 downto 0);
        variable expected_rs   : STD_LOGIC;
    begin
        wait until rising_edge(clk);
        wait until falling_edge(clk);
        reset <= '0';

        for i in 0 to 11 loop
            case i is
                when 0  => expected_data := "00111000";
                when 1  => expected_data := "00001100";
                when 2  => expected_data := "00000001";
                when 3  => expected_data := "10000100";
                when 4  => expected_data := "01010111";
                when 5  => expected_data := "01000101";
                when 6  => expected_data := "01001100";
                when 7  => expected_data := "00101101";
                when 8  => expected_data := "01000011";
                when 9  => expected_data := "01001111";
                when 10 => expected_data := "01001101";
                when others => expected_data := "01000101";
            end case;

            if i < 4 then
                expected_rs := '0';
            else
                expected_rs := '1';
            end if;

            wait until EN = '1';
            wait for 1 ns;
            assert data = expected_data and RS = expected_rs
                report "LCD sent an unexpected data byte or RS value"
                severity failure;
            wait until EN = '0';
        end loop;

        wait for 1 ns;
        assert EN = '0'
            report "LCD enable should be low after the final byte"
            severity failure;
        report "LCD interface test bench passed" severity note;
        wait;
    end process;
end Test;
