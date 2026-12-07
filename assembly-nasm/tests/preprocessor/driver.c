#include <stdio.h>

long long soma_ate(long long n);
long long conta3(long long a, long long b, long long c);
long long soma_passo(long long n, long long p);
long long soma_regressiva(long long n);
long long soma_menor(long long n);
long long conta_ne(long long n);
long long conta_ge(long long n);

/* Exemplos de preprocessor/example.asm */
long long exemplo_simples(void);
long long exemplo_aninhado(void);

static int passou = 0;
static int falhou = 0;

static void confere(const char *nome, long long obtido, long long esperado)
{
    if (obtido == esperado) {
        printf("PASS  %s = %lld\n", nome, obtido);
        passou++;
    } else {
        printf("FAIL  %s: obtido %lld, esperado %lld\n", nome, obtido, esperado);
        falhou++;
    }
}

int main(void)
{
    confere("soma_ate(10)", soma_ate(10), 55);
    confere("soma_ate(0)", soma_ate(0), 0);                    /* zero iterações */
    confere("conta3(2, 3, 4)", conta3(2, 3, 4), 24);
    confere("soma_passo(10, 2)", soma_passo(10, 2), 25);       /* 1+3+5+7+9 */
    confere("soma_regressiva(10)", soma_regressiva(10), 55);   /* 10+9+...+1 */
    confere("soma_menor(5)", soma_menor(5), 10);               /* 0+1+2+3+4 (o 5 fica de fora) */
    confere("conta_ne(5)", conta_ne(5), 5);                    /* 5 voltas */
    confere("conta_ge(5)", conta_ge(5), 6);                    /* 5, 4, 3, 2, 1, 0 */
    confere("conta_ge(0)", conta_ge(0), 1);                    /* o limite entra no laço */
    confere("exemplo_simples()", exemplo_simples(), 15);       /* 1+2+3+4+5 */
    confere("exemplo_aninhado()", exemplo_aninhado(), 6);      /* 3 * 2 */

    printf("\n%d passaram, %d falharam\n", passou, falhou);
    return falhou ? 1 : 0;
}
