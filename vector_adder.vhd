--------------------------------------------------------------------------------
-- Somador/Subtrator Vetorial de 32 bits
-- Arquitetura de Computadores - Atividade Prática AVX
--------------------------------------------------------------------------------
-- Descrição:
--   Circuito combinacional que implementa somador/subtrator vetorial
--   Opera sobre números inteiros de 4, 8, 16 e 32 bits
--   Projetado para baixa latência usando Carry-Lookahead
--------------------------------------------------------------------------------
-- Entradas:
--   A_i       : Operando A (32 bits)
--   B_i       : Operando B (32 bits)
--   mode_i    : '0' = Adição, '1' = Subtração
--   vecSize_i : "00" = 4 bits (8 números), "01" = 8 bits (4 números),
--               "10" = 16 bits (2 números), "11" = 32 bits (1 número)
-- Saída:
--   S_o       : Resultado (32 bits)
--------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity vector_adder is
    Port (
        A_i       : in  STD_LOGIC_VECTOR(31 downto 0);
        B_i       : in  STD_LOGIC_VECTOR(31 downto 0);
        mode_i    : in  STD_LOGIC;  -- 0: ADD, 1: SUB
        vecSize_i : in  STD_LOGIC_VECTOR(1 downto 0);
        S_o       : out STD_LOGIC_VECTOR(31 downto 0)
    );
end vector_adder;

architecture Behavioral of vector_adder is
    
    -- Sinais internos para carry entre blocos
    signal carry_4bit  : STD_LOGIC_VECTOR(7 downto 0);  -- 8 blocos de 4 bits
    signal carry_8bit  : STD_LOGIC_VECTOR(3 downto 0);  -- 4 blocos de 8 bits
    signal carry_16bit : STD_LOGIC_VECTOR(1 downto 0);  -- 2 blocos de 16 bits
    
    -- B processado (invertido se subtração)
    signal B_processed : STD_LOGIC_VECTOR(31 downto 0);
    
    -- Resultados de cada modo
    signal result_4bit  : STD_LOGIC_VECTOR(31 downto 0);
    signal result_8bit  : STD_LOGIC_VECTOR(31 downto 0);
    signal result_16bit : STD_LOGIC_VECTOR(31 downto 0);
    signal result_32bit : STD_LOGIC_VECTOR(31 downto 0);
    
    -- Componente: Somador de 4 bits com Carry-Lookahead
    component adder_4bit_cla is
        Port (
            A    : in  STD_LOGIC_VECTOR(3 downto 0);
            B    : in  STD_LOGIC_VECTOR(3 downto 0);
            Cin  : in  STD_LOGIC;
            S    : out STD_LOGIC_VECTOR(3 downto 0);
            Cout : out STD_LOGIC
        );
    end component;
    
begin
    
    -- Processa B: inverte bits se modo subtração (complemento de 2)
    B_processed <= B_i when mode_i = '0' else not B_i;
    
    --------------------------------------------------------------------------------
    -- MODO 1: 8 números de 4 bits (vecSize = "00")
    --------------------------------------------------------------------------------
    gen_4bit: for i in 0 to 7 generate
        adder_4bit_inst: adder_4bit_cla
            port map (
                A    => A_i((i*4+3) downto (i*4)),
                B    => B_processed((i*4+3) downto (i*4)),
                Cin  => mode_i,  -- Cin = 1 para subtração (complemento de 2)
                S    => result_4bit((i*4+3) downto (i*4)),
                Cout => carry_4bit(i)
            );
    end generate;
    
    --------------------------------------------------------------------------------
    -- MODO 2: 4 números de 8 bits (vecSize = "01")
    --------------------------------------------------------------------------------
    gen_8bit: for i in 0 to 3 generate
        -- Primeiro bloco de 4 bits (LSB)
        adder_8bit_low: adder_4bit_cla
            port map (
                A    => A_i((i*8+3) downto (i*8)),
                B    => B_processed((i*8+3) downto (i*8)),
                Cin  => mode_i,
                S    => result_8bit((i*8+3) downto (i*8)),
                Cout => carry_8bit(i)
            );
        
        -- Segundo bloco de 4 bits (MSB) - propaga carry
        adder_8bit_high: adder_4bit_cla
            port map (
                A    => A_i((i*8+7) downto (i*8+4)),
                B    => B_processed((i*8+7) downto (i*8+4)),
                Cin  => carry_8bit(i),
                S    => result_8bit((i*8+7) downto (i*8+4)),
                Cout => open
            );
    end generate;
    
    --------------------------------------------------------------------------------
    -- MODO 3: 2 números de 16 bits (vecSize = "10")
    --------------------------------------------------------------------------------
    gen_16bit: for i in 0 to 1 generate
        signal temp_carry_16 : STD_LOGIC_VECTOR(3 downto 0);
    begin
        -- 4 blocos de 4 bits em cascata
        adder_16bit_0: adder_4bit_cla
            port map (
                A    => A_i((i*16+3) downto (i*16)),
                B    => B_processed((i*16+3) downto (i*16)),
                Cin  => mode_i,
                S    => result_16bit((i*16+3) downto (i*16)),
                Cout => temp_carry_16(0)
            );
        
        adder_16bit_1: adder_4bit_cla
            port map (
                A    => A_i((i*16+7) downto (i*16+4)),
                B    => B_processed((i*16+7) downto (i*16+4)),
                Cin  => temp_carry_16(0),
                S    => result_16bit((i*16+7) downto (i*16+4)),
                Cout => temp_carry_16(1)
            );
        
        adder_16bit_2: adder_4bit_cla
            port map (
                A    => A_i((i*16+11) downto (i*16+8)),
                B    => B_processed((i*16+11) downto (i*16+8)),
                Cin  => temp_carry_16(1),
                S    => result_16bit((i*16+11) downto (i*16+8)),
                Cout => temp_carry_16(2)
            );
        
        adder_16bit_3: adder_4bit_cla
            port map (
                A    => A_i((i*16+15) downto (i*16+12)),
                B    => B_processed((i*16+15) downto (i*16+12)),
                Cin  => temp_carry_16(2),
                S    => result_16bit((i*16+15) downto (i*16+12)),
                Cout => carry_16bit(i)
            );
    end generate;
    
    --------------------------------------------------------------------------------
    -- MODO 4: 1 número de 32 bits (vecSize = "11")
    --------------------------------------------------------------------------------
    gen_32bit: block
        signal temp_carry_32 : STD_LOGIC_VECTOR(7 downto 0);
    begin
        -- 8 blocos de 4 bits em cascata
        gen_32bit_blocks: for i in 0 to 7 generate
            signal cin_32 : STD_LOGIC;
        begin
            cin_32 <= mode_i when i = 0 else temp_carry_32(i-1);
            
            adder_32bit_block: adder_4bit_cla
                port map (
                    A    => A_i((i*4+3) downto (i*4)),
                    B    => B_processed((i*4+3) downto (i*4)),
                    Cin  => cin_32,
                    S    => result_32bit((i*4+3) downto (i*4)),
                    Cout => temp_carry_32(i)
                );
        end generate;
    end block;
    
    --------------------------------------------------------------------------------
    -- Multiplexador de saída baseado em vecSize_i
    --------------------------------------------------------------------------------
    process(vecSize_i, result_4bit, result_8bit, result_16bit, result_32bit)
    begin
        case vecSize_i is
            when "00"   => S_o <= result_4bit;   -- 8 x 4-bit
            when "01"   => S_o <= result_8bit;   -- 4 x 8-bit
            when "10"   => S_o <= result_16bit;  -- 2 x 16-bit
            when "11"   => S_o <= result_32bit;  -- 1 x 32-bit
            when others => S_o <= (others => '0');
        end case;
    end process;
    
end Behavioral;

--------------------------------------------------------------------------------
-- Componente: Somador de 4 bits com Carry-Lookahead
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity adder_4bit_cla is
    Port (
        A    : in  STD_LOGIC_VECTOR(3 downto 0);
        B    : in  STD_LOGIC_VECTOR(3 downto 0);
        Cin  : in  STD_LOGIC;
        S    : out STD_LOGIC_VECTOR(3 downto 0);
        Cout : out STD_LOGIC
    );
end adder_4bit_cla;

architecture Behavioral of adder_4bit_cla is
    signal P : STD_LOGIC_VECTOR(3 downto 0);  -- Propagate
    signal G : STD_LOGIC_VECTOR(3 downto 0);  -- Generate
    signal C : STD_LOGIC_VECTOR(4 downto 0);  -- Carry interno
begin
    
    -- Sinais Propagate e Generate
    P <= A xor B;
    G <= A and B;
    
    -- Carry inicial
    C(0) <= Cin;
    
    -- Lógica de Carry-Lookahead (reduz latência)
    C(1) <= G(0) or (P(0) and C(0));
    C(2) <= G(1) or (P(1) and G(0)) or (P(1) and P(0) and C(0));
    C(3) <= G(2) or (P(2) and G(1)) or (P(2) and P(1) and G(0)) or 
            (P(2) and P(1) and P(0) and C(0));
    C(4) <= G(3) or (P(3) and G(2)) or (P(3) and P(2) and G(1)) or 
            (P(3) and P(2) and P(1) and G(0)) or 
            (P(3) and P(2) and P(1) and P(0) and C(0));
    
    -- Soma
    S <= P xor C(3 downto 0);
    
    -- Carry out
    Cout <= C(4);
    
end Behavioral;
