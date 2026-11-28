; for.inc — simula: for (i = ini; i <= fim; i += passo)
%ifndef FOR_INC
%define FOR_INC

; uso: for contador, inicio, fim [, passo]   (passo padrão = 1)
%macro for 3-4 1
    %push for
    %define %$contador %1
    %define %$passo %4
    mov %1, %2
%$for_inicio:
    cmp %1, %3
    jg %$for_fim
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