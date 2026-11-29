#include <stdio.h>

long long soma_ate(long long n);

int main(void)
{
    long long r = soma_ate(10);
    printf("soma_ate(10) = %lld (esperado 55)\n", r);
    return r == 55 ? 0 : 1;
}