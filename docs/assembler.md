# Tarefa 6: parâmetros de linha de comando de C para NASM

Um programa em C ([assembler/main.c](../assembler/main.c)) recebe `argc`/`argv` do sistema e os repassa para a rotina `processar_argumentos`, escrita em NASM x86-64 ([assembler/args.asm](../assembler/args.asm)). A rotina imprime a quantidade de argumentos e cada `argv[i]` usando `printf` da biblioteca C.

## Fluxo da chamada

```
shell ──► runtime C (_start / mainCRTStartup)
            │  monta argc e argv[] (vetor de ponteiros char*, terminado em NULL)
            ▼
          main(argc, argv)                     [main.c]
            │  processar_argumentos(argc, argv)
            │  → o compilador coloca argc/argv nos registradores da ABI
            ▼
          processar_argumentos                 [args.asm]
            │  enter: cria o frame e grava argc/argv em [rbp-8]/[rbp-16]
            │  para i em 0..argc-1: printf("argv[%d] = %s\n", i, argv[i])
            │  leave: desaloca o frame
            ▼
          retorna 0 em eax → código de saída do processo
```

Em memória, `argv` é um ponteiro para um vetor de ponteiros de 8 bytes. Por isso o i-ésimo argumento é lido com `mov reg, [argv + i*8]`.

## Estrutura da rotina (conforme os slides)

A rotina segue o esqueleto apresentado em aula ("NASM: Interface com C"):

| Elemento dos slides | Uso em `args.asm` |
|---|---|
| `segment .data` / `segment .text` | strings de formato em `.data`, código em `.text` |
| `global` / `extern` | `global processar_argumentos` exporta para o C; `extern printf` importa da biblioteca C |
| `enter <locals>, 0` / `leave` | cria e desfaz o frame; nível 0 para rotinas chamadas pelo C |
| Parâmetros na memória, acessados via base da pilha | `argc` em `[rbp-8]`, `argv` em `[rbp-16]`, `i` em `[rbp-24]` (variáveis *automatic*) |
| Retorno em `EAX` (`mov eax, 0`) | retorna 0 ("tudo ok") para o `main` |
| Identificadores globais sem underscore no gcc/Linux | símbolo `processar_argumentos`, sem underscore nos dois sistemas: o prefixo `_` dos slides vale para C em 32 bits no Windows, mas não para o gcc no Linux nem para o x86-64 do Windows (MinGW-w64) |
| `%define`, `%ifidn` (montagem condicional) | escolhem registradores e shadow space pelo formato `-f` |
| `default rel` | endereços relativos ao RIP |
| Labels locais (`.loop`, `.fim`) | laço sobre `argv`; o NASM os trata como `processar_argumentos.loop` e `processar_argumentos.fim`, presos ao último rótulo sem ponto |
| Endereçamento base + índice × escala | `argv[i]` lido com `[argv + i*8]` |

O driver em C segue o "Driver C" dos slides: `ret_status = processar_argumentos(argc, argv); return ret_status;`.

## Adaptação para 64 bits

Os slides descrevem a convenção cdecl de 32 bits, em que o chamador empilha os parâmetros e a rotina os lê em `[ebp+8]`, `[ebp+12]`. Em x86-64 os primeiros parâmetros vêm em **registradores**. Por isso a rotina grava `argc`/`argv` no frame logo depois do `enter`, e daí em diante tudo funciona como nos slides, via `[rbp - offset]`.

| | Linux | Windows |
|---|---|---|
| Formato do objeto | `nasm -f elf64` | `nasm -f win64` |
| 1º parâmetro (`argc` / formato do printf) | `rdi` | `rcx` |
| 2º parâmetro (`argv` / `%d`) | `rsi` | `rdx` |
| 3º parâmetro (`%s`) | `rdx` | `r8` |
| Área reservada para o chamado (shadow space) | não há | 32 bytes, incluídos no `enter` |

Outros detalhes de 64 bits:
- `argc` é `int`, então o laço compara `i` e `argc` com sinal (`cmp eax, ARGC` seguido de `jge`), como o `i < argc` de C. Os 32 bits de `argc` e `i` ficam em `dword`; `argv` é ponteiro e ocupa um `qword`.
- O tamanho do frame (`enter 32, 0`, ou 64 no Windows) é múltiplo de 16, o que mantém a pilha alinhada em 16 bytes a cada `call`, como a biblioteca C exige em 64 bits.
- `mov eax, 0` antes de cada `printf`: na ABI System V (Linux), uma função variádica recebe em `al` um limite superior para a quantidade de registradores vetoriais (`xmm0` a `xmm7`) usados nos argumentos. Aqui nenhum é usado, então 0. A ABI do Windows x64 não usa `al`: nas funções variádicas, um argumento de ponto flutuante vai também no registrador inteiro correspondente. No Windows a instrução é inofensiva, e a rotina a mantém para usar o mesmo código nos dois sistemas.
- No Linux, o Makefile linka com `-no-pie`, o que permite o `call printf` direto, e com `-z noexecstack`, que marca a pilha como não executável.

## Compilação

**Linux**: requer `nasm`, `gcc` e `make` (`sudo apt install nasm gcc make`).

**Windows**: usar o [MSYS2](https://www.msys2.org/) com o ambiente UCRT64 ou MINGW64:
```
pacman -S mingw-w64-ucrt-x86_64-gcc mingw-w64-ucrt-x86_64-nasm make
```
O Makefile detecta `OS=Windows_NT` e passa a usar `-f win64` e as extensões `.obj` e `.exe`.

**Argumentos em UTF-8 no Windows**: por padrão, o runtime C do Windows converte a linha de comando para a página de código ANSI do sistema (em geral Windows-1252), e `ação` chegaria como `61 E7 E3 6F` em vez de `61 C3 A7 C3 A3 6F`. Para evitar isso sem mudar o código C ou NASM, [assembler/args.manifest](../assembler/args.manifest) define `activeCodePage` como `UTF-8`, e [assembler/args.rc](../assembler/args.rc) o incorpora ao executável. No Windows, o Makefile compila o `.rc` com `windres` (que vem com o gcc do MinGW-w64) e liga o objeto resultante a `build/args.exe`; uma alteração no manifesto recompila o recurso e refaz a ligação. No Linux nada muda. O `activeCodePage` exige **Windows 10 versão 1903 ou superior**; em versões anteriores o manifesto é ignorado e os argumentos voltam a usar a página de código ANSI.

```
./build/args.exe "ação" | od -An -tx1   # deve conter 61 c3 a7 c3 a3 6f
```

```
make assembler        # gera build/args (build/args.exe no Windows)
make test-assembler   # testes de integração
make examples         # exemplos de execução das duas tarefas
make clean
```

Os demais alvos estão no [README](../README.md).

## Exemplos de execução

Saída real no Linux x86-64:

```
$ ./build/args
Quantidade de argumentos: 1
argv[0] = ./build/args

$ ./build/args ola mundo 42
Quantidade de argumentos: 4
argv[0] = ./build/args
argv[1] = ola
argv[2] = mundo
argv[3] = 42

$ ./build/args "argumento com espacos" ""
Quantidade de argumentos: 3
argv[0] = ./build/args
argv[1] = argumento com espacos
argv[2] = 
```

Observações:
- `argv[0]` é sempre o nome do programa, então `argc ≥ 1`.
- Aspas agrupam um argumento: `"argumento com espacos"` chega como **um** elemento de `argv`. Quem separa os argumentos é o shell (no Linux) ou o runtime C (no Windows), não o programa.
- Uma string vazia `""` também é um argumento válido.

## Testes de integração

[tests/assembler/run_tests.sh](../tests/assembler/run_tests.sh) executa o binário com vários conjuntos de argumentos e compara a saída com a esperada. O caminho em `argv[0]` e os `\r` do Windows são normalizados antes da comparação. Em todos os casos o script também exige código de saída 0; o código é capturado antes da normalização, pois depois de `saida="$(binario | normalizar)"` o `PIPESTATUS` já não guarda o status do binário.

| Caso | O que verifica |
|---|---|
| sem argumentos | `argc = 1`, só `argv[0]` |
| um / vários argumentos | ordem e indexação |
| argumento com espaços | aspas preservam o argumento inteiro |
| argumento vazio | `""` é contado e impresso |
| `%d`, `%s%n` | argumento passado como dado, nunca como string de formato |
| UTF-8 (`ação`) | bytes repassados sem alteração |
| `-5`, `--verbose` | opções não são interpretadas |
| 100 argumentos | laço e endereçamento `[argv + i*8]` |

```
$ make test-assembler
PASS  sem argumentos
PASS  um argumento
PASS  vários argumentos
PASS  argumento com espaços
PASS  argumento vazio
PASS  especificadores de formato como dado
PASS  caracteres UTF-8
PASS  números negativos e opções
PASS  100 argumentos

Resultado: 9 passaram, 0 falharam
```
