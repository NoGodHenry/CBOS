.SUFFIXES:
.DELETE_ON_ERROR:

V2_WORKSPACE ?= .
V2_ENTRY     ?= main.v2

BUILD  := build
V2_LL  := $(BUILD)/cbos.ll

V2_LL_OBJ := $(BUILD)/cbos.v2.ll.o
V2_OBJ    := $(abspath $(BUILD)/cbos.v2.o)

V2_TARGET := --target=x86_64-unknown-none-elf
V2_CFLAGS := -O2 -g -ffreestanding -fno-pic -ffunction-sections -fdata-sections \
             -mno-red-zone -mno-mmx -mno-sse -mcmodel=kernel -Wno-override-module

LIMINE_DIR := loader/limine

ASM_ROOT   ?= $(V2_WORKSPACE)
ASM_PRUNE  := -path '$(ASM_ROOT)/$(BUILD)' -o -path '$(ASM_ROOT)/$(LIMINE_DIR)' -o -path '*/.git'
ASM_FIND    = find '$(ASM_ROOT)' \( $(ASM_PRUNE) \) -prune -o -type f -name '$(1)' -print

ASM_S_SRCS    := $(sort $(shell $(call ASM_FIND,*.S)))
ASM_s_SRCS    := $(sort $(shell $(call ASM_FIND,*.s)))
ASM_NASM_SRCS := $(sort $(shell $(call ASM_FIND,*.asm)) $(shell $(call ASM_FIND,*.nasm)))

ASM_OBJDIR    := $(BUILD)/asm
ASM_S_OBJS    := $(patsubst ./%,%,$(ASM_S_SRCS:%=$(ASM_OBJDIR)/%.o))
ASM_s_OBJS    := $(patsubst ./%,%,$(ASM_s_SRCS:%=$(ASM_OBJDIR)/%.o))
ASM_NASM_OBJS := $(patsubst ./%,%,$(ASM_NASM_SRCS:%=$(ASM_OBJDIR)/%.o))
ASM_OBJS      := $(ASM_S_OBJS) $(ASM_s_OBJS) $(ASM_NASM_OBJS)

ASM_CC     ?= clang
ASM_CFLAGS := $(V2_TARGET) -g -ffreestanding -fno-pic -mno-red-zone -mcmodel=kernel \
              -Wa,--noexecstack
NASM       ?= nasm
NASMFLAGS  := -felf64 -g
LD         ?= ld
LDFLAGS_R  := -r -m elf_x86_64

C_ROOT   ?= $(V2_WORKSPACE)
C_PRUNE  := -path '$(C_ROOT)/$(BUILD)' -o -path '$(C_ROOT)/loader' -o -path '*/.git'
C_SRCS   := $(sort $(shell find '$(C_ROOT)' \( $(C_PRUNE) \) -prune -o -type f -name '*.c' -print))

C_OBJDIR := $(BUILD)/c
C_OBJS   := $(C_SRCS:%=$(C_OBJDIR)/%.o)

C_CC       ?= clang
C_CPPFLAGS ?=
C_CFLAGS   := $(V2_TARGET) -O2 -g -ffreestanding -fno-pic -fno-stack-protector \
              -ffunction-sections -fdata-sections \
              -mno-red-zone -mno-mmx -mno-sse -mcmodel=kernel -Wall -Wextra

.PHONY: all v2-llvm limine asm c clean distclean
all: limine

.PHONY: FORCE
FORCE:
$(V2_LL).new: FORCE
	@mkdir -p $(BUILD)
	$(V2C) -w "$(V2_WORKSPACE)" -i "$(V2_ENTRY)" -o "$@"

$(V2_LL): $(V2_LL).new
	@if ! cmp -s $< $@ 2>/dev/null; then cp $< $@; echo "V2 IR updated"; fi
	@touch -c $@ 2>/dev/null || true

v2-llvm: $(V2_LL)

asm: $(ASM_OBJS)

c: $(C_OBJS)

$(V2_LL_OBJ): $(V2_LL)
	clang $(V2_TARGET) $(V2_CFLAGS) -c $< -o $@

$(ASM_S_OBJS): $(ASM_OBJDIR)/%.o: %
	@mkdir -p $(dir $@)
	$(ASM_CC) $(ASM_CFLAGS) -MMD -MP -MF $(@:.o=.d) -c $< -o $@

$(ASM_s_OBJS): $(ASM_OBJDIR)/%.o: %
	@mkdir -p $(dir $@)
	$(ASM_CC) $(ASM_CFLAGS) -c $< -o $@

$(ASM_NASM_OBJS): $(ASM_OBJDIR)/%.o: %
	@mkdir -p $(dir $@)
	$(NASM) $(NASMFLAGS) -MD $(@:.o=.d) -MP $< -o $@

$(C_OBJS): $(C_OBJDIR)/%.o: %
	@mkdir -p $(dir $@)
	$(C_CC) $(C_CPPFLAGS) $(C_CFLAGS) -MMD -MP -MF $(@:.o=.d) -c $< -o $@

$(V2_OBJ): $(V2_LL_OBJ) $(ASM_OBJS) $(C_OBJS)
	$(LD) $(LDFLAGS_R) $^ -o $@

-include $(ASM_OBJS:.o=.d) $(C_OBJS:.o=.d)

limine: $(V2_OBJ)
	$(MAKE) -C $(LIMINE_DIR) V2_OBJ="$(V2_OBJ)"

limine-%: $(V2_OBJ)
	$(MAKE) -C $(LIMINE_DIR) V2_OBJ="$(V2_OBJ)" $*

clean:
	rm -rf $(BUILD)
	-$(MAKE) -C $(LIMINE_DIR) clean

distclean: clean
	-$(MAKE) -C $(LIMINE_DIR) distclean