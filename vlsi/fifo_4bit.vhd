library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity FIFO_4bit is
    Port (
        clk     : in  STD_LOGIC;
        rst     : in  STD_LOGIC;
        enr     : in  STD_LOGIC;
        enw     : in  STD_LOGIC;
        datain  : in  STD_LOGIC_VECTOR(3 downto 0);
        dataout : out STD_LOGIC_VECTOR(3 downto 0);
        full    : out STD_LOGIC;
        empty   : out STD_LOGIC
    );
end FIFO_4bit;

architecture Behavioral of FIFO_4bit is
    constant FIFO_DEPTH : positive := 8;
    type memory_type is array (0 to FIFO_DEPTH - 1) of STD_LOGIC_VECTOR(3 downto 0);

    signal memory     : memory_type;
    signal read_ptr   : UNSIGNED(2 downto 0) := (others => '0');
    signal write_ptr  : UNSIGNED(2 downto 0) := (others => '0');
    signal item_count : UNSIGNED(3 downto 0) := (others => '0');
begin
    full  <= '1' when item_count = to_unsigned(FIFO_DEPTH, item_count'length) else '0';
    empty <= '1' when item_count = to_unsigned(0, item_count'length) else '0';

    process(clk, rst)
    begin
        if rst = '1' then
            read_ptr <= (others => '0');
            write_ptr <= (others => '0');
            item_count <= (others => '0');
            dataout <= (others => '0');
        elsif rising_edge(clk) then
            if enw = '1' and enr = '0' and item_count < to_unsigned(FIFO_DEPTH, item_count'length) then
                memory(to_integer(write_ptr)) <= datain;
                write_ptr <= write_ptr + 1;
                item_count <= item_count + 1;
            elsif enr = '1' and enw = '0' and
                  item_count /= to_unsigned(0, item_count'length) then
                dataout <= memory(to_integer(read_ptr));
                read_ptr <= read_ptr + 1;
                item_count <= item_count - 1;
            end if;
        end if;
    end process;
end Behavioral;

-- Test bench code
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity FIFO_4bit_tb is
end FIFO_4bit_tb;

architecture Test of FIFO_4bit_tb is
    signal clk     : STD_LOGIC := '0';
    signal rst     : STD_LOGIC := '1';
    signal enr     : STD_LOGIC := '0';
    signal enw     : STD_LOGIC := '0';
    signal datain  : STD_LOGIC_VECTOR(3 downto 0) := (others => '0');
    signal dataout : STD_LOGIC_VECTOR(3 downto 0);
    signal full    : STD_LOGIC;
    signal empty   : STD_LOGIC;
begin
    clk <= not clk after 5 ns;

    uut: entity work.FIFO_4bit
        port map (
            clk => clk,
            rst => rst,
            enr => enr,
            enw => enw,
            datain => datain,
            dataout => dataout,
            full => full,
            empty => empty
        );

    stimulus: process
    begin
        wait until rising_edge(clk);
        wait for 1 ns;
        assert empty = '1' and full = '0'
            report "FIFO reset status is incorrect" severity failure;

        wait until falling_edge(clk);
        rst <= '0';
        for i in 0 to 7 loop
            datain <= STD_LOGIC_VECTOR(to_unsigned(i, datain'length));
            enw <= '1';
            wait until rising_edge(clk);
            wait for 1 ns;
            enw <= '0';
            if i < 7 then
                assert full = '0'
                    report "FIFO reported full before all entries were written"
                    severity failure;
            end if;
            wait until falling_edge(clk);
        end loop;
        assert full = '1' and empty = '0'
            report "FIFO full status is incorrect" severity failure;

        for i in 0 to 7 loop
            enr <= '1';
            wait until rising_edge(clk);
            wait for 1 ns;
            assert unsigned(dataout) = to_unsigned(i, dataout'length)
                report "FIFO data was not read in first-in, first-out order"
                severity failure;
            enr <= '0';
            wait until falling_edge(clk);
        end loop;
        assert empty = '1' and full = '0'
            report "FIFO empty status is incorrect after reading all entries"
            severity failure;

        report "FIFO test bench passed" severity note;
        wait;
    end process;
end Test;
