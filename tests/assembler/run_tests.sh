#!/usr/bin/env bash
# Testes de integração do montador. Use 'make test-assembler'.
set -u

BIN="${1:-build/args}"

if [[ ! -x "$BIN" && ! -x "$BIN.exe" ]]; then
    echo "Binário não encontrado: $BIN (rode 'make test-assembler')" >&2
    exit 2
fi

passou=0
falhou=0

normalizar() {
    tr -d '\r' | sed 's/^argv\[0\] = .*/argv[0] = <prog>/'
}

run_case() {
    local nome="$1" esperado="$2"
    shift 2

    # O código de saída é lido antes da normalização: depois de uma
    # substituição de comando com pipe, PIPESTATUS não guarda o status do binário.
    local bruto obtido status
    bruto="$("$BIN" "$@")"
    status=$?
    obtido="$(printf '%s\n' "$bruto" | normalizar)"

    if [[ "$obtido" == "$esperado" && $status -eq 0 ]]; then
        echo "PASS  $nome"
        passou=$((passou + 1))
    else
        echo "FAIL  $nome (código de saída: $status)"
        diff <(printf '%s\n' "$esperado") <(printf '%s\n' "$obtido") | sed 's/^/      /'
        falhou=$((falhou + 1))
    fi
}

run_case "sem argumentos" \
"Quantidade de argumentos: 1
argv[0] = <prog>"

run_case "um argumento" \
"Quantidade de argumentos: 2
argv[0] = <prog>
argv[1] = ola" \
    ola

run_case "vários argumentos" \
"Quantidade de argumentos: 4
argv[0] = <prog>
argv[1] = um
argv[2] = dois
argv[3] = 3" \
    um dois 3

run_case "argumento com espaços" \
"Quantidade de argumentos: 2
argv[0] = <prog>
argv[1] = ola mundo" \
    "ola mundo"

# Note o espaço após '=' em argv[1]: o formato é "argv[%d] = %s" e %s é vazio.
run_case "argumento vazio" \
"Quantidade de argumentos: 3
argv[0] = <prog>
argv[1] =$(printf ' ')
argv[2] = fim" \
    "" fim

# Especificadores de formato nos argumentos devem ser impressos literalmente:
# o argumento é passado como dado (%s), nunca como string de formato.
run_case "especificadores de formato como dado" \
"Quantidade de argumentos: 3
argv[0] = <prog>
argv[1] = %d
argv[2] = %s%n" \
    "%d" "%s%n"

run_case "caracteres UTF-8" \
"Quantidade de argumentos: 2
argv[0] = <prog>
argv[1] = ação" \
    "ação"

run_case "números negativos e opções" \
"Quantidade de argumentos: 4
argv[0] = <prog>
argv[1] = -5
argv[2] = --verbose
argv[3] = -x=1" \
    -5 --verbose -x=1

# Muitos argumentos: exercita o laço e o endereçamento [argv + i*8]
N=100
args=()
esperado="Quantidade de argumentos: $((N + 1))
argv[0] = <prog>"
for ((i = 1; i <= N; i++)); do
    args+=("arg$i")
    esperado+=$'\n'"argv[$i] = arg$i"
done
run_case "$N argumentos" "$esperado" "${args[@]}"

echo
echo "Resultado: $passou passaram, $falhou falharam"
[[ $falhou -eq 0 ]]
