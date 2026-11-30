# Software Básico: NASM

Trabalho da disciplina de Software Básico (CIC0104) da Universidade de Brasília (UnB), semestre 2026/2.

## Integrantes

| Nome | Matrícula |
| --- | --- |
| Ana Sarah Nagata | 242023176 |
| Davi Salomão Soares Corrêa | 242036844 |
| Kamily Silva Andrade Crispim | 242009945 |
| Pedro Fernandes de Oliveira | 231006177 |

## Objetivos

- **Pré-processador (Tarefa 1):** construir macros para simular o comando `for` em C.
- **Montador NASM (Tarefa 6):** demonstrar como lidar com a passagem de parâmetros via linha de comando em NASM a partir de um programa em C.

## Requisitos técnicos

- Arquitetura x86-64 (64 bits).
- Compatibilidade com Linux e Windows.
- Montador NASM.
- Compilador GCC.
- Sistema de compilação GNU Make.

## Como compilar e executar

O Makefile compila as duas tarefas, cada uma com seu próprio executável. No Windows (MSYS2 com MinGW-w64), os executáveis recebem a extensão `.exe`.

| Alvo | O que faz |
|---|---|
| `make` | compila as duas tarefas |
| `make assembler` | gera `build/args` (Tarefa 6) |
| `make preprocessor` | gera `build/for_example`, que executa os exemplos de `preprocessor/example.asm` (Tarefa 1) |
| `make test` | executa os testes das duas tarefas; para na primeira suíte que falhar |
| `make test-assembler` | testes de integração do montador |
| `make test-preprocessor` | testes das macros `for`/`endfor`, incluindo os dois exemplos |
| `make examples` | exemplos de execução das duas tarefas |
| `make expand` | mostra a expansão de `preprocessor/example.asm` pelo pré-processador |
| `make clean` | remove o diretório `build/` |

```
make
./build/args ola "mundo 2"   # Tarefa 6 com argumentos
./build/for_example          # Tarefa 1: resultados dos exemplos
make test
```

O `make test` roda primeiro os testes do montador e interrompe a execução se algum falhar. Para executar as duas suítes mesmo quando uma delas falhar, use `make -k test`; o código de saída continua indicando a falha.

Documentação técnica:

- [docs/processor.md](docs/processor.md): macros `for`/`endfor`, expansão, limitações e testes.
- [docs/assembler.md](docs/assembler.md): convenções de chamada, compilação no Windows (MSYS2) e exemplos.

## Organização do projeto

| Diretório | Finalidade |
|---|---|
| `preprocessor/` | Tarefa de pré-processador. |
| `assembler/` | Tarefa de montador NASM. |
| `common/` | Recursos compartilhados. |
| `docs/` | Documentação técnica. |
| `tests/` | Testes dos programas (compilados pelo Makefile). |
