# Somador/Subtrator Vetorial de 32 bits
## Atividade Prática AVX - Arquitetura de Computadores

---

## 📋 Descrição do Projeto

Este projeto implementa um **circuito combinacional de somador/subtrator vetorial de 32 bits** em VHDL, simulando o comportamento das instruções AVX (Advanced Vector Extensions) encontradas em processadores modernos Intel/AMD.

O circuito opera sobre números inteiros de **4, 8, 16 e 32 bits**, permitindo operações vetoriais paralelas.

---

## 🎯 Especificações

### Entradas
- **A_i** (32 bits): Operando A
- **B_i** (32 bits): Operando B
- **mode_i** (1 bit): Modo de operação
  - `0` = Adição
  - `1` = Subtração
- **vecSize_i** (2 bits): Tamanho do vetor
  - `00` = 8 números de 4 bits
  - `01` = 4 números de 8 bits
  - `10` = 2 números de 16 bits
  - `11` = 1 número de 32 bits

### Saída
- **S_o** (32 bits): Resultado da operação

---

## 📁 Arquivos do Projeto

```
Vector-Sum/
├── vector_adder.vhd          ← Módulo principal (somador vetorial)
├── vector_adder_tb.vhd       ← Testbench VHDL completo
├── analise_validacao.js      ← Script de análise e validação
└── README.md                 ← Este arquivo
```

---

## 🔧 Tecnologia Utilizada

### Carry-Lookahead Adder (CLA)

O projeto utiliza **Carry-Lookahead** para reduzir latência:

**Vantagens:**
- ⚡ **2x mais rápido** que Ripple-Carry
- 🎯 Latência previsível e constante
- 📊 Escalável para diferentes tamanhos

**Trade-off:**
- 📐 Usa mais portas lógicas (~3x mais área)
- 💡 Ideal para sistemas de alta performance

### Arquitetura Bit-Sliced

Baseado nos CIs clássicos:
- **74S181** (ALU de 4 bits)
- **74S182** (Carry-Lookahead Generator)

---

## 🚀 Como Usar

### 1. Simulação em VHDL (GHDL, ModelSim, Vivado)

```bash
# Compilar
ghdl -a vector_adder.vhd
ghdl -a vector_adder_tb.vhd

# Elaborar
ghdl -e vector_adder_tb

# Executar
ghdl -r vector_adder_tb

# Ver forma de onda (opcional)
ghdl -r vector_adder_tb --wave=output.ghw
gtkwave output.ghw
```

### 2. Validação com JavaScript

```bash
node analise_validacao.js
```

**Saída esperada:**
```
═══════════════════════════════════════
ANÁLISE E VALIDAÇÃO - SOMADOR VETORIAL AVX
═══════════════════════════════════════

--- TESTE 1: Modo 4 bits ---
✓ PASS: 4-bit ADD básico
✓ PASS: 4-bit ADD overflow
✓ PASS: 4-bit SUB

Total: 15 testes
Aprovados: 15
Taxa de sucesso: 100%
```

---

## 📊 Análise de Performance

### Latência (em unidades de atraso de porta)

| Modo | Números | Latência CLA | Latência Ripple |
|------|---------|--------------|-----------------|
| 4-bit | 8 | 4 | 8 |
| 8-bit | 4 | 8 | 16 |
| 16-bit | 2 | 16 | 32 |
| 32-bit | 1 | 32 | 64 |

**Speedup médio: 2x**

### Recursos (Portas Lógicas)

| Componente | Quantidade |
|-----------|-----------|
| Blocos CLA 4-bit | 8 |
| Multiplexador 32-bit | 1 |
| Lógica de controle | ~10 portas |
| **TOTAL** | **~360 portas** |

**Comparação:**
- Ripple-Carry 32-bit: ~96 portas
- Este projeto (CLA): ~360 portas
- **Trade-off: 3.75x mais área para 2x menos latência**

---

## 🧪 Testes Implementados

### Testbench VHDL (`vector_adder_tb.vhd`)

15 casos de teste cobrindo:
- ✅ Adição básica em todos os modos
- ✅ Subtração em todos os modos
- ✅ Overflow e underflow
- ✅ Propagação de carry
- ✅ Casos extremos (zeros, máximos)

### Script de Validação (`analise_validacao.js`)

- ✅ Simulação do circuito em software
- ✅ Validação funcional
- ✅ Análise de latência
- ✅ Análise de recursos
- ✅ Comparações com outras arquiteturas

---

## 💡 Exemplos de Uso

### Exemplo 1: Soma de 8 números de 4 bits

```
Entrada:
  A = 0x12345678  (1,2,3,4,5,6,7,8 em decimal)
  B = 0x11111111  (1,1,1,1,1,1,1,1 em decimal)
  mode = 0 (ADD)
  vecSize = 00 (4-bit)

Saída:
  S = 0x23456789  (2,3,4,5,6,7,8,9 em decimal)
```

### Exemplo 2: Subtração de 2 números de 16 bits

```
Entrada:
  A = 0x10002000  (4096, 8192 em decimal)
  B = 0x01000100  (256, 256 em decimal)
  mode = 1 (SUB)
  vecSize = 10 (16-bit)

Saída:
  S = 0x0F001F00  (3840, 7936 em decimal)
```

---

## 🎓 Conceitos de Arquitetura Abordados

### 1. SIMD (Single Instruction, Multiple Data)
- Uma instrução opera em múltiplos dados simultaneamente
- Simulação de instruções AVX-512 da Intel

### 2. Carry-Lookahead
- Reduz latência ao calcular carries em paralelo
- Trade-off área vs. velocidade

### 3. Bit-Slicing
- Reutilização de blocos menores para construir unidades maiores
- Inspirado em 74S181 e 74S182

### 4. Complemento de 2
- Subtração implementada via complemento de 2
- Inverte B e adiciona carry inicial

---

## 📝 Para o Relatório

### Seções Sugeridas

1. **Introdução**
   - Contexto de instruções vetoriais (AVX)
   - Objetivo do projeto

2. **Projeto do Circuito**
   - Diagrama de blocos
   - Descrição do Carry-Lookahead
   - Multiplexação dos modos

3. **Implementação**
   - Código VHDL comentado
   - Decisões de projeto

4. **Validação**
   - Casos de teste
   - Resultados do testbench

5. **Análise de Performance**
   - Latência vs. Ripple-Carry
   - Recursos utilizados
   - Trade-offs

6. **Conclusões**
   - Objetivos alcançados
   - Possíveis melhorias

---

## 🔍 Otimizações Possíveis

### Para Performance
1. **Kogge-Stone Adder**
   - Latência O(log n) vs O(n)
   - Mais área, mas muito mais rápido

2. **Carry-Skip Adder**
   - Híbrido entre ripple e lookahead
   - Melhor balanço área/velocidade

3. **Pipeline**
   - Dividir em estágios
   - Aumenta throughput (não latência)

### Para Área
1. **Carry-Select Adder**
   - Menos área que CLA puro
   - Latência intermediária

2. **Ripple-Carry com Skip**
   - Mínima área
   - Aceitável para aplicações não críticas

---

## 🌐 Aplicações Reais

### Processamento de Imagens
- Pixels RGB (8 bits cada)
- 4 pixels processados em paralelo

### Processamento de Áudio
- Samples de 16 bits
- 2 canais stereo em paralelo

### Criptografia
- Operações de 32 bits
- Hash functions, cifras

### Machine Learning
- Operações em lote
- Quantização de 8 bits

---

## 📚 Referências

1. **Intel 64 and IA-32 Architectures Software Developer's Manual**
   - Volume 1: Basic Architecture
   - Instruções AVX-512

2. **Digital Design and Computer Architecture** (Harris & Harris)
   - Capítulo sobre Arithmetic Circuits

3. **Texas Instruments**
   - Datasheet 74S181 (4-bit ALU)
   - Datasheet 74S182 (Carry-Lookahead Generator)

4. **Projeto de Referência**
   - https://github.com/danilosantiago162/Somador-Vetorial

---

## ✅ Checklist de Entrega

- [x] Módulo VHDL principal (`vector_adder.vhd`)
- [x] Testbench VHDL (`vector_adder_tb.vhd`)
- [x] Script de análise (`analise_validacao.js`)
- [x] Documentação (README.md)
- [ ] Diagrama de blocos do circuito
- [ ] Síntese e implementação (se aplicável)
- [ ] Relatório descritivo

---

## 🆘 Troubleshooting

### Erro de compilação VHDL
**Problema:** `entity not found`
**Solução:** Compile `vector_adder.vhd` antes de `vector_adder_tb.vhd`

### Testes falhando
**Problema:** Resultado incorreto
**Solução:** Verifique se está usando subtração (complemento de 2) corretamente

### JavaScript não encontra Node
**Problema:** `node: command not found`
**Solução:** Instale Node.js de https://nodejs.org/

---

## 👥 Autores

Mateus Chrysóstomo de Siqueira/Erik Branco/ Paulo Vitor / Arthur Freitas

**Disciplina:** Arquitetura de Computadores  
**Professor:* Diego Leonel Cadette Dutra.  
**Data:** 20/03/2026

---

**Baseado em:** Computer Organization and Design (Patterson & Hennessy)  
**Inspirado em:** Instruções AVX-512 da Intel e projeto de referência no GitHub
