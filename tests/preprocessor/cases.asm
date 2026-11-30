; Casos de teste das macros for/endfor. Cada rotina é chamada pelo driver.c.
default rel
%include "for.inc"

; Em x86-64 os parâmetros chegam em registradores diferentes por sistema
; (mesma técnica de assembler/args.asm)
%ifidn __OUTPUT_FORMAT__, win64
    %define ARG1    rcx
    %define ARG2    rdx
    %define ARG3    r8
%else
    %define ARG1    rdi
    %define ARG2    rsi
    %define ARG3    rdx
%endif

segment .text
global soma_ate, conta3, soma_passo, soma_regressiva, soma_menor, conta_ne, conta_ge

; long long soma_ate(long long n)  ->  1 + 2 + ... + n   (laço simples, cond le)
soma_ate:
    mov rax, 0              ; o retorno para o C sai em RAX
    for r9, 1, le, ARG1     ; r9 pode ser alterado sem salvar (convenção de chamada)
        add rax, r9
    endfor
    ret

; long long conta3(long long a, long long b, long long c)  ->  a * b * c   (3 níveis)
conta3:
    mov rax, 0
    for r9, 1, le, ARG1
        for r10, 1, le, ARG2
            for r11, 1, le, ARG3
                inc rax
            endfor
        endfor
    endfor
    ret

; long long soma_passo(long long n, long long p)  ->  1 + (1+p) + (1+2p) ... <= n
soma_passo:
    mov rax, 0
    for r9, 1, le, ARG1, ARG2   ; 5º parâmetro = passo
        add rax, r9
    endfor
    ret

; long long soma_regressiva(long long n)  ->  n + (n-1) + ... + 1   (cond g, passo negativo)
soma_regressiva:
    mov rax, 0
    for r9, ARG1, g, 0, -1
        add rax, r9
    endfor
    ret

; long long soma_menor(long long n)  ->  0 + 1 + ... + (n-1)   (cond l: limite exclusivo, salto jge)
soma_menor:
    mov rax, 0
    for r9, 0, l, ARG1
        add rax, r9
    endfor
    ret

; long long conta_ne(long long n)  ->  n   (cond ne: roda até o contador ser igual ao limite, salto je)
; Só chame com n >= 0: com n negativo o contador nunca chega ao limite e o laço não termina.
conta_ne:
    mov rax, 0
    for r9, 0, ne, ARG1
        inc rax
    endfor
    ret

; long long conta_ge(long long n)  ->  n + 1   (cond ge: de n até 0 inclusive, passo negativo, salto jl)
; Com g o resultado seria n, pois o 0 ficaria de fora.
conta_ge:
    mov rax, 0
    for r9, ARG1, ge, 0, -1
        inc rax
    endfor
    ret
