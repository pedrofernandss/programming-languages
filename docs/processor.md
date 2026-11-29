# Tarefa 1: macros `for` / `endfor` no pré-processador do NASM

As macros `for` e `endfor` (`preprocessor/for.inc`) simulam o comando `for` de C. Tudo acontece no **pré-processador** do NASM: antes de montar, cada `for`/`endfor` é trocado por instruções comuns (`mov`, `cmp`, `jg`, `add`, `jmp`). O arquivo `preprocessor/example.asm` exemplifica o uso, simples e aninhado.

## Fluxo da expansão

```
example.asm
   │  %include "for.inc"      (macros for/endfor)
   ▼
pré-processador NASM          (nasm -E mostra este passo)
   │  for     → mov contador,inicio ; rótulo ; cmp contador,fim ; jg fim
   │  endfor  → add contador,passo ; jmp inicio ; rótulo ; %pop
   ▼
código assembly puro (só mov, cmp, jg, add, jmp)
   ▼
montador NASM → objeto (.o) → executável
```

## Sintaxe

```nasm
%include "for.inc"

for contador, inicio, fim [, passo]     ; passo padrão = 1
    ; corpo
endfor
```

Equivale a `for (contador = inicio; contador <= fim; contador += passo)`. O contador é um registrador; início, fim e passo são registradores ou constantes. O limite é inclusivo (`<=`) e a comparação é com sinal (`jg`).

## Estrutura das macros (conforme os slides)

As macros seguem o modelo de `repeat`/`until` e de `if`/`else`/`endif` apresentados em aula (parte 3, slides 15 e 18).

| Elemento dos slides | Uso em `for.inc` |
|---|---|
| `%macro nome min-max defaults` / `%endmacro` | `%macro for 3-4 1`: de 3 a 4 parâmetros; o 4º (passo) vale 1 por padrão |
| `%1`, `%2`, ... | parâmetros `contador`, `inicio`, `fim` e `passo` |
| `%push` / `%pop` | `for` abre o contexto `for`; `endfor` o fecha |
| `%$rotulo`  | `%$for_inicio` e `%$for_fim`, exclusivos de cada contexto |
| `%define %$macrolocal` | `%$contador` e `%$passo` levam dados do `for` ao `endfor` |
| `%ifctx`  | `endfor` confere que o contexto do topo é `for` |
| `%error`  | `endfor` sem `for` interrompe a montagem |
| `%ifndef` + `%define` | guarda `FOR_INC` evita incluir o arquivo duas vezes |

### Pilha de contextos e aninhamento

Cada `for` empilha um contexto novo, e cada `endfor` desempilha o do topo. Por isso os rótulos de um laço interno nunca colidem com os do externo:

```
for r9, ...       %push  → pilha: [A]
  for r10, ...    %push  → pilha: [A, B]      %$for_inicio de B ≠ o de A
  endfor          %pop   → pilha: [A]
endfor            %pop   → pilha: []
```

## Adaptação para 64 bits

As macros só manipulam texto, então não mudam entre 32 e 64 bits. A adaptação está nos registradores usados nos exemplos e nos testes:

- Contadores em `r9`, `r10` e `r11`: a convenção de chamada permite alterá-los sem salvar, e não coincidem com os registradores de parâmetros. Cada nível aninhado usa um registrador diferente.
- Acumulador e retorno em `rax`.
- Operandos são registradores de 64 bits, por isso os parâmetros dos testes são `long long`.

| | Linux | Windows |
|---|---|---|
| Formato do objeto | `nasm -f elf64` | `nasm -f win64` |
| 1º parâmetro | `rdi` | `rcx` |
| 2º parâmetro | `rsi` | `rdx` |
| 3º parâmetro | `rdx` | `r8` |

O arquivo `tests/preprocessor/casos.asm` escolhe os registradores pelo formato com `%ifidn __OUTPUT_FORMAT__, win64`.

## Compilação

Requer `nasm` e `gcc` (instalação como em [assembler.md](assembler.md)). A opção `-I` informa onde está o `for.inc`, e a barra final é obrigatória.

```
nasm -f elf64 -Ipreprocessor/ preprocessor/example.asm -o build/example.o   # Linux
nasm -f win64 -Ipreprocessor/ preprocessor/example.asm -o build/example.o   # Windows (MSYS2)
```

## Exemplos de expansão

`nasm -E -Ipreprocessor/ preprocessor/example.asm` mostra o resultado do pré-processador (as linhas `%line` são marcadores internos e foram omitidas abaixo).

**Laço simples** (`exemplo_simples`): `for r9, 1, 5` com `add rax, r9`.

```nasm
exemplo_simples:
 mov rax, 0
 mov r9, 1
..@3.for_inicio:
 cmp r9, 5
 jg ..@3.for_fim
 add rax, r9
 add r9, 1
 jmp ..@3.for_inicio
..@3.for_fim:
 ret
```

**Laços aninhados** (`exemplo_aninhado`): cada `for` gera rótulos próprios (`..@6` e `..@8`), e o interno fecha antes do externo.

```nasm
exemplo_aninhado:
 mov rax, 0
 mov r9, 1
..@6.for_inicio:
 cmp r9, 3
 jg ..@6.for_fim
 mov r10, 1
..@8.for_inicio:
 cmp r10, 2
 jg ..@8.for_fim
 inc rax
 add r10, 1
 jmp ..@8.for_inicio
..@8.for_fim:
 add r9, 1
 jmp ..@6.for_inicio
..@6.for_fim:
 ret
```

Observações:

- Os números (`..@3`, `..@6`, `..@8`) são sorteados pelo NASM e podem variar.
- Um `endfor` sem `for` é rejeitado: o `%error` de `for.inc` interrompe a montagem com a mensagem `endfor sem 'for' correspondente`.

## Limitações

- Só conta **para cima**: o salto é sempre `jg`, então um passo negativo não gera laço decrescente.
- O limite é inclusivo (`<=`), ao contrário do `<` mais comum em C.
- A comparação é com sinal; para valores sem sinal seria preciso `ja`.
- O corpo não pode alterar o contador nem o registrador do limite.

## Testes

`tests/preprocessor/run_tests.sh` compila `casos.asm` (rotinas NASM que usam `for`/`endfor`) e `driver.c`, e executa. O driver chama cada rotina e compara o valor retornado com o esperado.

| Rotina | Retorno | O que verifica |
|---|---|---|
| `soma_ate(n)` | 1 + 2 + ... + n | laço simples, inclusive `n = 0` |
| `conta2(n, m)` | n · m | 2 níveis aninhados |
| `conta3(a, b, c)` | a · b · c | 3 níveis aninhados |
| `soma_passo(n, p)` | 1 + (1+p) + (1+2p) + ... ≤ n | passo diferente de 1 |
| `zero_iter()` | 0 | início maior que o fim: o corpo não executa |

```
$ bash tests/preprocessor/run_tests.sh
PASS  soma_ate(10) = 55
PASS  soma_ate(0) = 0
PASS  conta2(3, 4) = 12
PASS  conta2(5, 0) = 0
PASS  conta3(2, 3, 4) = 24
PASS  soma_passo(10, 2) = 25
PASS  soma_passo(10, 3) = 22
PASS  zero_iter() = 0

8 passaram, 0 falharam
```