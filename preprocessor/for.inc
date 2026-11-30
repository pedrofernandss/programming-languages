; for.inc: simula for (i = ini; i <cond> limite; i += passo)
; uso: for contador, inicio, cond, limite [, passo]   (passo padrão = 1)
; cond: l (<), le (<=), g (>), ge (>=) comparam COM sinal;
;       ne (!=) testa só a igualdade e independe de sinal
%ifndef FOR_INC
%define FOR_INC

%macro for 4-5 1
    %push for
    %define %$contador %1
    %define %$passo %5
    mov %1, %2
%$for_inicio:
    cmp %1, %4
    j%-3 %$for_fim        
%endmacro

%macro endfor 0
    %ifctx for
        add %$contador, %$passo
        jmp %$for_inicio
%$for_fim:
        %pop
    %else
        %error "endfor sem 'for' correspondente"
    %endif
%endmacro

%endif
