CC     := gcc
NASM   := nasm
CFLAGS := -Wall -Wextra -std=c11 -m64 -O2
BUILD  := build

ifeq ($(OS),Windows_NT)
    NASMFMT := win64
    EXE     := .exe
    OBJ     := .obj
    LDFLAGS :=
else
    NASMFMT := elf64
    EXE     :=
    OBJ     := .o
    LDFLAGS := -no-pie -z noexecstack
endif

ASM_DIR := assembler
BIN     := $(BUILD)/args$(EXE)
OBJS    := $(BUILD)/main$(OBJ) $(BUILD)/args_asm$(OBJ)

.PHONY: all test examples clean

all: $(BIN)

$(BIN): $(OBJS)
	$(CC) $(CFLAGS) $(LDFLAGS) -o $@ $^

$(BUILD)/main$(OBJ): $(ASM_DIR)/main.c $(ASM_DIR)/args.h | $(BUILD)
	$(CC) $(CFLAGS) -c $< -o $@

$(BUILD)/args_asm$(OBJ): $(ASM_DIR)/args.asm | $(BUILD)
	$(NASM) -f $(NASMFMT) $< -o $@

$(BUILD):
	mkdir -p $(BUILD)

test: $(BIN)
	bash tests/assembler/run_tests.sh $(BIN)

examples: $(BIN)
	@echo '$$ $(BIN)'
	@./$(BIN)
	@echo
	@echo '$$ $(BIN) ola mundo 42'
	@./$(BIN) ola mundo 42
	@echo
	@echo '$$ $(BIN) "argumento com espacos" ""'
	@./$(BIN) "argumento com espacos" ""

clean:
	rm -rf $(BUILD)
