# Makefile for Snake (NASM + LD)
# Directory structure:
#   ├── Snake.asm
#   ├── Makefile
#   └── Build/
#       ├── obj/
#       └── Snake

TARGET := Snake
ASM_SRC := Snake.asm

BUILD_DIR := Build
OBJ_DIR := $(BUILD_DIR)/obj
OBJ := $(OBJ_DIR)/$(TARGET).o
OUT := $(BUILD_DIR)/$(TARGET)

ASM := nasm
LD := ld

ASM_FLAGS := -f elf32
LD_FLAGS := -m elf_i386

.PHONY: all clean dirs

all: dirs $(OUT)

$(OUT): $(OBJ)
	$(LD) $(LD_FLAGS) $(OBJ) -o $(OUT)
	@echo "Linked → $(OUT)"

$(OBJ): $(ASM_SRC)
	$(ASM) $(ASM_FLAGS) $(ASM_SRC) -o $(OBJ)
	@echo "Assembled → $(OBJ)"

dirs:
	@mkdir -p $(OBJ_DIR)

clean:
	rm -rf $(BUILD_DIR)
	@echo "Cleaned build artifacts."

