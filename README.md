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

```
make                       # gera build/args (build/args.exe no Windows)
./build/args ola "mundo 2" # executa com argumentos
make test                  # testes de integração
make examples              # exemplos de execução
make clean
```

Detalhes das convenções de chamada, compilação no Windows (MSYS2) e exemplos em [docs/assembler.md](docs/assembler.md).

## Organização do projeto

| Diretório | Finalidade |
|---|---|
| `preprocessor/` | Tarefa de pré-processador. |
| `assembler/` | Tarefa de montador NASM. |
| `common/` | Recursos compartilhados. |
| `docs/` | Documentação técnica. |
| `tests/` | Testes dos programas. |
