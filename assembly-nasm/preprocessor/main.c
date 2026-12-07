#include <stdio.h>

/* Rotinas de preprocessor/example.asm, escritas com as macros for/endfor */
long long exemplo_simples(void);
long long exemplo_aninhado(void);

int main(void)
{
    printf("exemplo_simples()  = %lld\n", exemplo_simples());
    printf("exemplo_aninhado() = %lld\n", exemplo_aninhado());
    return 0;
}
