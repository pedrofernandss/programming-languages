
section .rodata
    formato_quantidade db "Quantidade de argumentos: %d", 10, 0
    formato_argumento db "argv[%d] = %s", 10, 0

section .text

global processar_argumentos
extern printf

processar_argumentos:
    ; Preserva os registradores
    push r12
    push r13
    push r14

    ; Armazena argc e argv
    mov r12d, edi
    mov r13, rsi

    ; Exibe a quantidade de argumentos
    lea rdi, [rel formato_quantidade]
    mov esi, r12d
    xor eax, eax
    call printf wrt ..plt

    ; Inicializa o índice
    xor r14d, r14d

.loop:
    ; Verifica se i >= argc
    cmp r14d, r12d
    jge .fim

    ; Exibe argv[i]
    lea rdi, [rel formato_argumento]
    mov esi, r14d
    mov rdx, [r13 + r14 * 8]
    xor eax, eax
    call printf wrt ..plt

    ; Incrementa o índice
    inc r14d
    jmp .loop

.fim:
    ; Restaura os registradores
    pop r14
    pop r13
    pop r12

    ; Retorna 0
    xor eax, eax
    ret

section .note.GNU-stack noalloc noexec nowrite progbits
