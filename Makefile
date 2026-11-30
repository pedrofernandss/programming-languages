CC     := gcc
NASM   := nasm
CFLAGS := -Wall -Wextra -std=c11 -m64 -O2
BUILD  := build

# O formato do objeto (-f) define a plataforma para o NASM
ifeq ($(OS),Windows_NT)
    NASMFMT := win64
    EXE     := .exe
    OBJ     := .obj
    LDFLAGS :=
    WINDRES := windres
else
    NASMFMT := elf64
    EXE     :=
    OBJ     := .o
    LDFLAGS := -no-pie -z noexecstack
endif

ASM_DIR := assembler
PRE_DIR := preprocessor
TST_DIR := tests

# Tarefa 6 (montador): build/args
ARGS_BIN  := $(BUILD)/args$(EXE)
ARGS_OBJS := $(BUILD)/args_main$(OBJ) $(BUILD)/args_asm$(OBJ)

# No Windows, o manifesto (activeCodePage = UTF-8) entra no executável como
# recurso, para que argv chegue em UTF-8 em vez da página de código ANSI.
ifeq ($(OS),Windows_NT)
    ARGS_OBJS += $(BUILD)/args_res$(OBJ)
endif

# Tarefa 1 (pré-processador): build/for_example executa preprocessor/example.asm
FOR_BIN  := $(BUILD)/for_example$(EXE)
FOR_OBJS := $(BUILD)/for_main$(OBJ) $(BUILD)/for_example_asm$(OBJ)

# Testes do pré-processador: casos próprios e os dois exemplos
PRE_TESTS      := $(BUILD)/pre_tests$(EXE)
PRE_TESTS_OBJS := $(BUILD)/pre_driver$(OBJ) $(BUILD)/pre_cases$(OBJ) $(BUILD)/for_example_asm$(OBJ)

.PHONY: all assembler preprocessor test test-assembler test-preprocessor \
        examples expand clean

all: assembler preprocessor

assembler: $(ARGS_BIN)

preprocessor: $(FOR_BIN)

# Ligação
$(ARGS_BIN): $(ARGS_OBJS)
	$(CC) $(CFLAGS) $(LDFLAGS) -o $@ $^

$(FOR_BIN): $(FOR_OBJS)
	$(CC) $(CFLAGS) $(LDFLAGS) -o $@ $^

$(PRE_TESTS): $(PRE_TESTS_OBJS)
	$(CC) $(CFLAGS) $(LDFLAGS) -o $@ $^

# Objetos em C
$(BUILD)/args_main$(OBJ): $(ASM_DIR)/main.c $(ASM_DIR)/args.h | $(BUILD)
	$(CC) $(CFLAGS) -c $< -o $@

$(BUILD)/for_main$(OBJ): $(PRE_DIR)/main.c | $(BUILD)
	$(CC) $(CFLAGS) -c $< -o $@

$(BUILD)/pre_driver$(OBJ): $(TST_DIR)/preprocessor/driver.c | $(BUILD)
	$(CC) $(CFLAGS) -c $< -o $@

# Objetos em NASM (os que incluem for.inc dependem dele)
$(BUILD)/args_asm$(OBJ): $(ASM_DIR)/args.asm | $(BUILD)
	$(NASM) -f $(NASMFMT) $< -o $@

# Recurso do Windows: o .rc referencia o manifesto, então ambos são dependências
$(BUILD)/args_res$(OBJ): $(ASM_DIR)/args.rc $(ASM_DIR)/args.manifest | $(BUILD)
	$(WINDRES) -I$(ASM_DIR) -O coff -i $< -o $@

$(BUILD)/for_example_asm$(OBJ): $(PRE_DIR)/example.asm $(PRE_DIR)/for.inc | $(BUILD)
	$(NASM) -f $(NASMFMT) -I$(PRE_DIR)/ $< -o $@

$(BUILD)/pre_cases$(OBJ): $(TST_DIR)/preprocessor/cases.asm $(PRE_DIR)/for.inc | $(BUILD)
	$(NASM) -f $(NASMFMT) -I$(PRE_DIR)/ $< -o $@

$(BUILD):
	mkdir -p $(BUILD)

# Testes
test: test-assembler test-preprocessor

test-assembler: $(ARGS_BIN)
	bash $(TST_DIR)/assembler/run_tests.sh $(ARGS_BIN)

test-preprocessor: $(PRE_TESTS)
	bash $(TST_DIR)/preprocessor/run_tests.sh $(PRE_TESTS)

# Exemplos de execução das duas tarefas
examples: $(ARGS_BIN) $(FOR_BIN)
	@echo '$$ $(ARGS_BIN)'
	@./$(ARGS_BIN)
	@echo
	@echo '$$ $(ARGS_BIN) ola mundo 42'
	@./$(ARGS_BIN) ola mundo 42
	@echo
	@echo '$$ $(ARGS_BIN) "argumento com espacos" ""'
	@./$(ARGS_BIN) "argumento com espacos" ""
	@echo
	@echo '$$ $(FOR_BIN)'
	@./$(FOR_BIN)

# Saída do pré-processador para example.asm, sem os marcadores %line
expand:
	bash -o pipefail -c '$(NASM) -E -I$(PRE_DIR)/ $(PRE_DIR)/example.asm | sed "/^%line/d"'

clean:
	rm -rf $(BUILD)
