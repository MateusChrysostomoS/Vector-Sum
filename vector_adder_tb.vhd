--------------------------------------------------------------------------------
-- Testbench para Somador/Subtrator Vetorial
-- Arquitetura de Computadores - Atividade Prática AVX
--------------------------------------------------------------------------------
-- Realiza testes automatizados do circuito em todos os modos
--------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use STD.TEXTIO.ALL;
use IEEE.STD_LOGIC_TEXTIO.ALL;

entity vector_adder_tb is
end vector_adder_tb;

architecture Behavioral of vector_adder_tb is
    
    -- Component Declaration
    component vector_adder is
        Port (
            A_i       : in  STD_LOGIC_VECTOR(31 downto 0);
            B_i       : in  STD_LOGIC_VECTOR(31 downto 0);
            mode_i    : in  STD_LOGIC;
            vecSize_i : in  STD_LOGIC_VECTOR(1 downto 0);
            S_o       : out STD_LOGIC_VECTOR(31 downto 0)
        );
    end component;
    
    -- Test signals
    signal A_i       : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal B_i       : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal mode_i    : STD_LOGIC := '0';
    signal vecSize_i : STD_LOGIC_VECTOR(1 downto 0) := "00";
    signal S_o       : STD_LOGIC_VECTOR(31 downto 0);
    
    -- Control signals
    signal test_complete : boolean := false;
    
    -- Contadores de teste
    signal total_tests : integer := 0;
    signal passed_tests : integer := 0;
    signal failed_tests : integer := 0;
    
begin
    
    -- Instantiate Unit Under Test (UUT)
    uut: vector_adder
        port map (
            A_i       => A_i,
            B_i       => B_i,
            mode_i    => mode_i,
            vecSize_i => vecSize_i,
            S_o       => S_o
        );
    
    -- Test Process
    stim_proc: process
        variable expected : STD_LOGIC_VECTOR(31 downto 0);
        variable a_val, b_val, result : integer;
        variable line_out : line;
        
        -- Procedure para verificar resultado
        procedure check_result(
            test_name : in string;
            expected  : in STD_LOGIC_VECTOR(31 downto 0)
        ) is
            variable match : boolean;
        begin
            total_tests <= total_tests + 1;
            match := (S_o = expected);
            
            if match then
                passed_tests <= passed_tests + 1;
                write(line_out, string'("PASS: "));
            else
                failed_tests <= failed_tests + 1;
                write(line_out, string'("FAIL: "));
            end if;
            
            write(line_out, test_name);
            writeline(output, line_out);
            
            if not match then
                write(line_out, string'("  Expected: "));
                hwrite(line_out, expected);
                write(line_out, string'(", Got: "));
                hwrite(line_out, S_o);
                writeline(output, line_out);
            end if;
        end procedure;
        
    begin
        write(line_out, string'("================================================================================"));
        writeline(output, line_out);
        write(line_out, string'("TESTBENCH: Somador/Subtrator Vetorial de 32 bits"));
        writeline(output, line_out);
        write(line_out, string'("================================================================================"));
        writeline(output, line_out);
        writeline(output, line_out);
        
        --------------------------------------------------------------------------------
        -- TESTE 1: Modo 4 bits (8 números de 4 bits)
        --------------------------------------------------------------------------------
        write(line_out, string'("--- TESTE 1: Modo 4 bits (8 números de 4 bits) ---"));
        writeline(output, line_out);
        
        vecSize_i <= "00";
        mode_i <= '0';  -- Adição
        
        -- Teste 1.1: Adição simples
        A_i <= x"12345678";  -- 1,2,3,4,5,6,7,8
        B_i <= x"11111111";  -- 1,1,1,1,1,1,1,1
        wait for 10 ns;
        expected := x"23456789";  -- 2,3,4,5,6,7,8,9
        check_result("4-bit ADD: 0x12345678 + 0x11111111", expected);
        
        -- Teste 1.2: Adição com overflow em um nibble
        A_i <= x"0F0F0F0F";  -- 15,15,15,15
        B_i <= x"01010101";  -- 1,1,1,1
        wait for 10 ns;
        expected := x"00000000";  -- Overflow em cada nibble (16 mod 16 = 0)
        check_result("4-bit ADD: 0x0F0F0F0F + 0x01010101 (overflow)", expected);
        
        -- Teste 1.3: Subtração
        mode_i <= '1';
        A_i <= x"55555555";  -- 5,5,5,5,5,5,5,5
        B_i <= x"22222222";  -- 2,2,2,2,2,2,2,2
        wait for 10 ns;
        expected := x"33333333";  -- 3,3,3,3,3,3,3,3
        check_result("4-bit SUB: 0x55555555 - 0x22222222", expected);
        
        writeline(output, line_out);
        
        --------------------------------------------------------------------------------
        -- TESTE 2: Modo 8 bits (4 números de 8 bits)
        --------------------------------------------------------------------------------
        write(line_out, string'("--- TESTE 2: Modo 8 bits (4 números de 8 bits) ---"));
        writeline(output, line_out);
        
        vecSize_i <= "01";
        mode_i <= '0';  -- Adição
        
        -- Teste 2.1: Adição simples
        A_i <= x"01020304";  -- 1, 2, 3, 4
        B_i <= x"0A0B0C0D";  -- 10, 11, 12, 13
        wait for 10 ns;
        expected := x"0B0D0F11";  -- 11, 13, 15, 17
        check_result("8-bit ADD: 0x01020304 + 0x0A0B0C0D", expected);
        
        -- Teste 2.2: Adição com carry entre nibbles
        A_i <= x"FF00FF00";  -- 255, 0, 255, 0
        B_i <= x"01010101";  -- 1, 1, 1, 1
        wait for 10 ns;
        expected := x"0001000l";  -- 0, 1, 0, 1 (overflow)
        check_result("8-bit ADD: 0xFF00FF00 + 0x01010101 (carry)", expected);
        
        -- Teste 2.3: Subtração
        mode_i <= '1';
        A_i <= x"64C8FF10";  -- 100, 200, 255, 16
        B_i <= x"3264320A";  -- 50, 100, 50, 10
        wait for 10 ns;
        expected := x"3264CD06";  -- 50, 100, 205, 6
        check_result("8-bit SUB: 0x64C8FF10 - 0x3264320A", expected);
        
        writeline(output, line_out);
        
        --------------------------------------------------------------------------------
        -- TESTE 3: Modo 16 bits (2 números de 16 bits)
        --------------------------------------------------------------------------------
        write(line_out, string'("--- TESTE 3: Modo 16 bits (2 números de 16 bits) ---"));
        writeline(output, line_out);
        
        vecSize_i <= "10";
        mode_i <= '0';  -- Adição
        
        -- Teste 3.1: Adição simples
        A_i <= x"01000200";  -- 256, 512
        B_i <= x"00010001";  -- 1, 1
        wait for 10 ns;
        expected := x"01010201";  -- 257, 513
        check_result("16-bit ADD: 0x01000200 + 0x00010001", expected);
        
        -- Teste 3.2: Adição com valores maiores
        A_i <= x"12345678";  -- 4660, 22136
        B_i <= x"ABCDEF01";  -- 43981, 61185
        wait for 10 ns;
        expected := x"BE024579";  -- 48642, 17785 (com overflow no segundo)
        check_result("16-bit ADD: 0x12345678 + 0xABCDEF01", expected);
        
        -- Teste 3.3: Subtração
        mode_i <= '1';
        A_i <= x"10002000";  -- 4096, 8192
        B_i <= x"01000100";  -- 256, 256
        wait for 10 ns;
        expected := x"0F001F00";  -- 3840, 7936
        check_result("16-bit SUB: 0x10002000 - 0x01000100", expected);
        
        writeline(output, line_out);
        
        --------------------------------------------------------------------------------
        -- TESTE 4: Modo 32 bits (1 número de 32 bits)
        --------------------------------------------------------------------------------
        write(line_out, string'("--- TESTE 4: Modo 32 bits (1 número de 32 bits) ---"));
        writeline(output, line_out);
        
        vecSize_i <= "11";
        mode_i <= '0';  -- Adição
        
        -- Teste 4.1: Adição simples
        A_i <= x"00000064";  -- 100
        B_i <= x"0000012C";  -- 300
        wait for 10 ns;
        expected := x"00000190";  -- 400
        check_result("32-bit ADD: 100 + 300", expected);
        
        -- Teste 4.2: Adição com valores grandes
        A_i <= x"12345678";
        B_i <= x"ABCDEF01";
        wait for 10 ns;
        expected := x"BE024579";
        check_result("32-bit ADD: 0x12345678 + 0xABCDEF01", expected);
        
        -- Teste 4.3: Subtração
        mode_i <= '1';
        A_i <= x"10000000";  -- 268435456
        B_i <= x"01000000";  -- 16777216
        wait for 10 ns;
        expected := x"0F000000";  -- 251658240
        check_result("32-bit SUB: 0x10000000 - 0x01000000", expected);
        
        -- Teste 4.4: Subtração que resulta em negativo (representação complemento de 2)
        A_i <= x"00000010";  -- 16
        B_i <= x"00000020";  -- 32
        wait for 10 ns;
        expected := x"FFFFFFF0";  -- -16 em complemento de 2
        check_result("32-bit SUB: 16 - 32 (negative result)", expected);
        
        writeline(output, line_out);
        
        --------------------------------------------------------------------------------
        -- TESTE 5: Casos extremos
        --------------------------------------------------------------------------------
        write(line_out, string'("--- TESTE 5: Casos extremos ---"));
        writeline(output, line_out);
        
        -- Teste 5.1: Adição de zeros
        vecSize_i <= "11";
        mode_i <= '0';
        A_i <= x"00000000";
        B_i <= x"00000000";
        wait for 10 ns;
        expected := x"00000000";
        check_result("32-bit ADD: 0 + 0", expected);
        
        -- Teste 5.2: Adição de máximos (overflow)
        A_i <= x"FFFFFFFF";
        B_i <= x"00000001";
        wait for 10 ns;
        expected := x"00000000";
        check_result("32-bit ADD: 0xFFFFFFFF + 1 (overflow)", expected);
        
        -- Teste 5.3: Subtração de iguais
        mode_i <= '1';
        A_i <= x"12345678";
        B_i <= x"12345678";
        wait for 10 ns;
        expected := x"00000000";
        check_result("32-bit SUB: equal values", expected);
        
        writeline(output, line_out);
        
        --------------------------------------------------------------------------------
        -- Relatório Final
        --------------------------------------------------------------------------------
        write(line_out, string'("================================================================================"));
        writeline(output, line_out);
        write(line_out, string'("RESUMO DOS TESTES"));
        writeline(output, line_out);
        write(line_out, string'("================================================================================"));
        writeline(output, line_out);
        write(line_out, string'("Total de testes: "));
        write(line_out, total_tests);
        writeline(output, line_out);
        write(line_out, string'("Testes aprovados: "));
        write(line_out, passed_tests);
        writeline(output, line_out);
        write(line_out, string'("Testes falhados: "));
        write(line_out, failed_tests);
        writeline(output, line_out);
        writeline(output, line_out);
        
        if failed_tests = 0 then
            write(line_out, string'("✓ TODOS OS TESTES PASSARAM!"));
        else
            write(line_out, string'("✗ ALGUNS TESTES FALHARAM!"));
        end if;
        writeline(output, line_out);
        write(line_out, string'("================================================================================"));
        writeline(output, line_out);
        
        test_complete <= true;
        wait;
    end process;
    
end Behavioral;
