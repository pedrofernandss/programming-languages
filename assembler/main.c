#include "args.h"

int main(int argc, char **argv)
{
    int ret_status;

    ret_status = processar_argumentos(argc, argv);
    return ret_status;
}
