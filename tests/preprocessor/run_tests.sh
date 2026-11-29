set -eu

cd "$(dirname "$0")/../.."

# O formato do objeto depende do sistema (mesma ideia do Makefile do assembler)
case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*) FMT=win64; EXE=.exe; LDFLAGS="" ;;
    *)                    FMT=elf64; EXE="";   LDFLAGS="-no-pie -z noexecstack" ;;
esac

mkdir -p build
nasm -f "$FMT" -Ipreprocessor/ tests/preprocessor/casos.asm -o build/pre_casos.o
gcc -Wall -Wextra -std=c11 -c tests/preprocessor/driver.c -o build/pre_driver.o
gcc $LDFLAGS -o "build/pre_tests$EXE" build/pre_driver.o build/pre_casos.o

./build/pre_tests"$EXE"