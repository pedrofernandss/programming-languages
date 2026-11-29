; Casos de teste das macros for/endfor. Cada rotina é chamada pelo driver.c.
default rel
%include "for.inc"

; Em x86-64 o 1º parâmetro chega em registradores diferentes por sistema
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
global soma_ate, conta2, conta3, soma_passo, zero_iter


; long long soma_ate(long long n)  ->  1 + 2 + ... + n
soma_ate:
    mov rax, 0              ; o retorno para o C sai em RAX
    for r9, 1, le, ARG1         ; r9 pode ser alterado sem salvar (convenção de chamada)
        add rax, r9
    endfor
    ret

; long long conta2(long long n, long long m)  ->  n * m   (2 níveis)
conta2:
    mov rax, 0
    for r9, 1, le, ARG1
        for r10, 1, le, ARG2
            inc rax
        endfor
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
    for r9, 1, le, ARG1, ARG2   ; 4º parâmetro = passo
        add rax, r9
    endfor
    ret

; long long zero_iter(void)  ->  0   (início > fim: o corpo nunca executa)
zero_iter:
    mov rax, 0
    for r9, 5, le, 1
        inc rax
    endfor
    ret