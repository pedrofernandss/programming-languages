; Exemplo de uso das macros for/endfor (preprocessor/for.inc).
; Ver a expansão:  nasm -E -Ipreprocessor/ preprocessor/example.asm
%include "for.inc"

segment .text
global exemplo_simples, exemplo_aninhado

; Em C:  for (r9 = 1; r9 <= 5; r9++) rax += r9;      -> rax = 15
exemplo_simples:
    mov rax, 0
    for r9, 1, le, 5
        add rax, r9
    endfor
    ret

; Em C:  for (r9 = 1; r9 <= 3; r9++)
;            for (r10 = 1; r10 <= 2; r10++)
;                rax++;                              -> rax = 6
exemplo_aninhado:
    mov rax, 0
    for r9, 1, le, 3
        for r10, 1, le, 2
            inc rax
        endfor
    endfor
    ret