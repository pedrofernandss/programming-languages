default rel                     ; endereços relativos ao RIP (diretiva DEFAULT)

; Montagem condicional: o formato do objeto (-f) define a plataforma
%ifidn __OUTPUT_FORMAT__, win64
    %define ARG1    rcx         ; Windows: 1º, 2º e 3º parâmetros
    %define ARG1d   ecx
    %define ARG2    rdx
    %define ARG2d   edx
    %define ARG3    r8
    %define SHADOW  32          ; área de 32 bytes reservada para o chamado
%else
    %define ARG1    rdi         ; Linux: 1º, 2º e 3º parâmetros
    %define ARG1d   edi
    %define ARG2    rsi
    %define ARG2d   esi
    %define ARG3    rdx
    %define SHADOW  0
%endif

; Variáveis locais (classe automatic) no frame, acessadas via RBP
%define ARGC    dword [rbp - 8]
%define ARGV    qword [rbp - 16]
%define I       dword [rbp - 24]
%define LOCAIS  32              ; 24 bytes usados, arredondado para 16

segment .data
    formato_quantidade db "Quantidade de argumentos: %d", 10, 0
    formato_argumento  db "argv[%d] = %s", 10, 0

segment .text
global processar_argumentos     ; exporta para o C (gcc em Linux: sem underscore)
extern printf                   ; importa da biblioteca C

processar_argumentos:
    enter LOCAIS + SHADOW, 0    ; cria o frame (nível 0 para rotinas C)

    ; Salva os parâmetros na memória do frame
    mov ARGC, ARG1d
    mov ARGV, ARG2

    ; printf("Quantidade de argumentos: %d\n", argc)
    lea ARG1, [formato_quantidade]
    mov ARG2d, ARGC
    mov eax, 0                  ; printf é variádica: 0 registradores vetoriais
    call printf

    mov I, 0                    ; i = 0

.loop:
    mov eax, I
    cmp eax, ARGC               ; i >= argc ?
    jge .fim

    ; printf("argv[%d] = %s\n", i, argv[i])
    lea ARG1, [formato_argumento]
    mov ARG2d, eax              ; i
    mov ARG3, ARGV
    mov ARG3, [ARG3 + rax*8]    ; argv[i]: cada ponteiro ocupa 8 bytes
    mov eax, 0
    call printf

    inc I                       ; i++
    jmp .loop

.fim:
    mov eax, 0                  ; retorna 0 para o programa C
    leave                       ; desaloca o frame
    ret
