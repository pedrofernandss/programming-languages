#include <stdio.h>

long long soma_ate(long long n);
long long conta2(long long n, long long m);
long long conta3(long long a, long long b, long long c);
long long soma_passo(long long n, long long p);
long long zero_iter(void);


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
    confere("soma_ate(0)", soma_ate(0), 0);
    confere("conta2(3, 4)", conta2(3, 4), 12);
    confere("conta2(5, 0)", conta2(5, 0), 0);
    confere("conta3(2, 3, 4)", conta3(2, 3, 4), 24);
    confere("soma_passo(10, 2)", soma_passo(10, 2), 25); 
    confere("soma_passo(10, 3)", soma_passo(10, 3), 22); 
    confere("zero_iter()", zero_iter(), 0);

    printf("\n%d passaram, %d falharam\n", passou, falhou);
    return falhou ? 1 : 0;
}