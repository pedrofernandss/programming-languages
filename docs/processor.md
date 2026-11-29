# Tarefa 1: macros `for` / `endfor` no pré-processador do NASM

As macros `for` e `endfor` (`preprocessor/for.inc`) simulam o comando `for` de C. Tudo acontece no **pré-processador** do NASM: antes de montar, cada `for`/`endfor` é trocado por instruções comuns (`mov`, `cmp`, um salto condicional, `add`, `jmp`). O arquivo `preprocessor/example.asm` exemplifica o uso, simples e aninhado.

## Fluxo da expansão

```
example.asm
   │  %include "for.inc"      (macros for/endfor)
   ▼
pré-processador NASM          (nasm -E mostra este passo)
   │  for     → mov contador,inicio ; rótulo ; cmp contador,limite ; salto inverso da condição
   │  endfor  → add contador,passo ; jmp inicio ; rótulo ; %pop
   ▼
código assembly puro (só mov, cmp, jcc, add, jmp)
   ▼
montador NASM → objeto (.o) → executável
```

## Sintaxe

```nasm
%include "for.inc"

for contador, inicio, cond, limite [, passo]     ; passo padrão = 1
    ; corpo
endfor
```

Equivale a `for (contador = inicio; contador <cond> limite; contador += passo)`. O contador é um registrador; início, limite e passo são registradores ou constantes. A condição `cond` é um código de condição do NASM; as cinco abaixo comparam **com sinal**.

| `cond` | Continua enquanto | Salto gerado (sai do laço quando a condição falha) |
|---|---|---|
| `l` | contador < limite | `jnl` (equivale a `jge`) |
| `le` | contador <= limite | `jnle` (equivale a `jg`) |
| `g` | contador > limite | `jng` (equivale a `jle`) |
| `ge` | contador >= limite | `jnge` (equivale a `jl`) |
| `ne` | contador != limite | `je` |

Para laço decrescente, use `g` ou `ge` com passo negativo: `for r9, 10, g, 0, -1`.

## Estrutura das macros (conforme os slides)

As macros seguem o modelo de `repeat`/`until` e de `if`/`else`/`endif` apresentados em aula (parte 3, slides 15 e 18).

| Elemento dos slides | Uso em `for.inc` |
|---|---|
| `%macro nome min-max defaults` / `%endmacro` | `%macro for 4-5 1`: de 4 a 5 parâmetros; o 5º (passo) vale 1 por padrão |
| `%1`, `%2`, ... | parâmetros `contador`, `inicio`, `cond`, `limite` e `passo` |
| código de condição como parâmetro: `%-3` | `j%-3` forma o salto para o **inverso** da condição informada (`l` → `jnl`) |
| `%push` / `%pop` | `for` abre o contexto `for`; `endfor` o fecha |
| `%$rotulo` | `%$for_inicio` e `%$for_fim`, exclusivos de cada contexto |
| `%define %$macrolocal` | `%$contador` e `%$passo` levam dados do `for` ao `endfor` |
| `%ifctx` | `endfor` confere que o contexto do topo é `for` |
| `%error` | `endfor` sem `for` interrompe a montagem |
| `%ifndef` + `%define` | guarda `FOR_INC` evita incluir o arquivo duas vezes |

O salto gerado é o **inverso** da condição porque ele decide se o laço **termina**: `for r9, 0, l, 5` continua enquanto `r9 < 5`, então sai quando `r9 >= 5`. O NASM escreve o inverso com o prefixo `n`: `l` vira `jnl`, o mesmo salto que `jge`.

Cada `for` empilha um contexto novo (`%push`) e cada `endfor` desempilha o do topo (`%pop`). Por isso os rótulos de um laço interno nunca colidem com os do externo.

## Adaptação para 64 bits

As macros só manipulam texto, então não mudam entre 32 e 64 bits. A adaptação está nos testes:

- Contadores em `r9`, `r10` e `r11`: a convenção de chamada permite alterá-los sem salvar, e não coincidem com os registradores de parâmetros. Cada nível aninhado usa um registrador diferente. O acumulador e o retorno ficam em `rax`.
- Os parâmetros chegam em `rdi`/`rsi`/`rdx` no Linux e em `rcx`/`rdx`/`r8` no Windows. O `cases.asm` escolhe pelo formato com `%ifidn __OUTPUT_FORMAT__, win64`.
- Compilar: `nasm -f elf64 -Ipreprocessor/ ...` (Linux) ou `-f win64` (Windows). O `-I` informa onde está o `for.inc` e precisa da barra final. Instalação das ferramentas em [assembler.md](assembler.md).

## Exemplo de expansão

`nasm -E -Ipreprocessor/ preprocessor/example.asm` mostra o resultado do pré-processador (sem os marcadores `%line`). Abaixo, o `exemplo_aninhado`, com dois `for` de condição `le`:

```nasm
exemplo_aninhado:
 mov rax, 0
 mov r9, 1
..@6.for_inicio:
 cmp r9, 3
 jnle ..@6.for_fim
 mov r10, 1
..@8.for_inicio:
 cmp r10, 2
 jnle ..@8.for_fim
 inc rax
 add r10, 1
 jmp ..@8.for_inicio
..@8.for_fim:
 add r9, 1
 jmp ..@6.for_inicio
..@6.for_fim:
 ret
```

Cada `for` gera rótulos próprios (`..@6` e `..@8`, números sorteados pelo NASM), e o interno fecha antes do externo.

Erros rejeitados pelo NASM:

- `endfor` sem `for`: `error: endfor sem 'for' correspondente`.
- Condição inválida, como `for r9, 1, xx, 5`: `error: macro parameter `%-3' is not a condition code`.

## Limitações

- Os códigos sem sinal (`b`, `be`, `a`, `ae`) também funcionam (`for r9, 0, b, 5` gera `jnb`), mas não estão na tabela nem nos testes.
- O corpo não pode alterar o contador nem o registrador do limite.
- Com `ne`, o laço só termina se o contador cair **exatamente** no limite (passo 2 com limite ímpar não termina).

## Testes

`tests/preprocessor/run_tests.sh` compila `cases.asm` (rotinas NASM que usam `for`/`endfor`) e `driver.c`, e executa. O driver chama cada rotina e compara o valor retornado com o esperado.

| Rotina | Retorno | Condição | O que verifica |
|---|---|---|---|
| `soma_ate(n)` | 1 + 2 + ... + n | `le` | laço simples, inclusive `n = 0` (zero iterações) |
| `conta3(a, b, c)` | a · b · c | `le` | 3 níveis aninhados |
| `soma_passo(n, p)` | 1 + (1+p) + (1+2p) + ... ≤ n | `le` | passo diferente de 1 |
| `soma_regressiva(n)` | n + (n-1) + ... + 1 | `g` | laço decrescente (passo negativo) |
| `soma_menor(n)` | 0 + 1 + ... + (n-1) | `l` | limite exclusivo |
| `conta_ne(n)` | n | `ne` | condição de diferença |

Os testes cobrem `le`, `g`, `l` e `ne`. A condição `ge` não tem teste próprio: só difere de `g` pelo salto gerado.

```
$ bash tests/preprocessor/run_tests.sh
PASS  soma_ate(10) = 55
PASS  soma_ate(0) = 0
PASS  conta3(2, 3, 4) = 24
PASS  soma_passo(10, 2) = 25
PASS  soma_regressiva(10) = 55
PASS  soma_menor(5) = 10
PASS  conta_ne(5) = 5

7 passaram, 0 falharam
```