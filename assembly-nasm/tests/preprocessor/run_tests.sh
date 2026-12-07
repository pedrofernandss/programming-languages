#!/usr/bin/env bash
# Executa os testes do pré-processador. A compilação fica no Makefile:
# use 'make test-preprocessor', que gera o binário e chama este script.
set -u

BIN="${1:-build/pre_tests}"

if [[ ! -x "$BIN" && ! -x "$BIN.exe" ]]; then
    echo "Binário não encontrado: $BIN (rode 'make test-preprocessor')" >&2
    exit 2
fi

"$BIN"
