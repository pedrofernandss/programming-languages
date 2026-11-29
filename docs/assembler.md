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
| Identificadores globais sem underscore no gcc/Linux | símbolo `processar_argumentos` |
| `%define`, `%ifidn` (montagem condicional) | escolhem registradores e shadow space pelo formato `-f` |
| `default rel` | endereços relativos ao RIP |
| Labels locais (`.loop`, `.fim`) | laço sobre `argv` |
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
- O tamanho do frame (`enter 32, 0`, ou 64 no Windows) é múltiplo de 16, o que mantém a pilha alinhada em 16 bytes a cada `call`, como a biblioteca C exige em 64 bits.
- `mov eax, 0` antes de cada `printf`: em 64 bits, uma função variádica recebe em `al` quantos registradores vetoriais foram usados. Aqui são 0.
- No Linux, o Makefile linka com `-no-pie`, o que permite o `call printf` direto, e com `-z noexecstack`, que marca a pilha como não executável.

## Compilação

**Linux**: requer `nasm`, `gcc` e `make` (`sudo apt install nasm gcc make`).

**Windows**: usar o [MSYS2](https://www.msys2.org/) com o ambiente UCRT64 ou MINGW64:
```
pacman -S mingw-w64-ucrt-x86_64-gcc mingw-w64-ucrt-x86_64-nasm make
```
O Makefile detecta `OS=Windows_NT` e passa a usar `-f win64` e a extensão `.exe`.

```
make            # gera build/args (build/args.exe no Windows)
make test       # testes de integração
make examples   # exemplos de execução
make clean
```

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

[tests/assembler/run_tests.sh](../tests/assembler/run_tests.sh) executa o binário com vários conjuntos de argumentos e compara a saída com a esperada. O caminho em `argv[0]` e os `\r` do Windows são normalizados antes da comparação.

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
| código de saída | rotina retorna 0 |

```
$ make test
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
