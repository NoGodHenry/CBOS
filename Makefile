.SUFFIXES:
.DELETE_ON_ERROR:

V2_WORKSPACE ?= .
V2_ENTRY     ?= main.v2

BUILD  := build
V2_LL  := $(BUILD)/cbos.ll

V2_LL_OBJ := $(BUILD)/cbos.v2.ll.o
V2_OBJ    := $(abspath $(BUILD)/cbos.v2.o)

V2_TARGET := --target=x86_64-unknown-none-elf
V2_OPT ?= -O2
V2_CFLAGS := $(V2_OPT) -g -ffreestanding -fno-pic -ffunction-sections -fdata-sections \
             -mno-red-zone -mno-mmx -mno-sse -mcmodel=kernel -Wno-override-module

LIMINE_DIR := loader/limine

# Source of the flat user program. Override with: make TEST_SRC=path/to/test.nasm
TEST_SRC ?= $(firstword $(sort $(shell find . \( -path './$(BUILD)' -o -path './loader' -o -path '*/.git' \) -prune -o -type f -name 'test.nasm' -print)))

ASM_ROOT   ?= $(V2_WORKSPACE)
ASM_PRUNE  := -path '$(ASM_ROOT)/$(BUILD)' -o -path '$(ASM_ROOT)/$(LIMINE_DIR)' -o -path '$(ASM_ROOT)/user' -o -path '*/.git'
ASM_FIND    = find '$(ASM_ROOT)' \( $(ASM_PRUNE) \) -prune -o -type f -name '$(1)' -print

ASM_S_SRCS    := $(sort $(shell $(call ASM_FIND,*.S)))
ASM_s_SRCS    := $(sort $(shell $(call ASM_FIND,*.s)))
# The user program is not part of the kernel.
ASM_NASM_SRCS := $(filter-out $(TEST_SRC),$(sort $(shell $(call ASM_FIND,*.asm)) $(shell $(call ASM_FIND,*.nasm))))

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
C_PRUNE  := -path '$(C_ROOT)/$(BUILD)' -o -path '$(C_ROOT)/loader' -o -path '$(C_ROOT)/user' -o -path '*/.git'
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
	$(V2C) --no-red-zone -w "$(V2_WORKSPACE)" -i "$(V2_ENTRY)" -o "$@" > $(BUILD)/v2c.log 2>&1 || (tail -40 $(BUILD)/v2c.log; exit 1)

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

# --- User space programs and FAT32 disk image -------------------------------

USER_DIR     := $(BUILD)/user
USER_OPT     ?= -O1
USER_CFLAGS  := $(V2_TARGET) $(USER_OPT) -fPIE -ffreestanding -fno-stack-protector \
                -ffunction-sections -fdata-sections -mno-red-zone -mno-mmx -mno-sse \
                -Wno-override-module
USER_LDFLAGS := -pie --no-dynamic-linker -T user.ld
OBJCOPY      ?= objcopy
LD_LLD       ?= ld.lld
MKFS_FAT     ?= mkfs.fat
MMD          ?= mmd
MCOPY        ?= mcopy
DISK_SIZE_MB ?= 64
DISK_IMG     := $(BUILD)/disk.img

USER_PROGRAMS := test
USER_BINS     := $(patsubst %,$(USER_DIR)/%.bin,$(USER_PROGRAMS))

.PHONY: user disk
user: $(USER_BINS)

$(USER_DIR):
	@mkdir -p $(USER_DIR)

# Flat binary assembled directly from one NASM file.
$(USER_DIR)/test.bin: $(TEST_SRC) | $(USER_DIR)
	@test -n "$(TEST_SRC)" || { echo "test.nasm not found, set TEST_SRC=path"; exit 1; }
	$(NASM) -f bin $< -o $@

$(USER_DIR)/runtime_syscall.o: user/runtime/syscall.nasm | $(USER_DIR)
	$(NASM) -f elf64 -g $< -o $@

$(USER_DIR)/runtime_unsafe.o: user/runtime/unsafe.c | $(USER_DIR)
	clang $(USER_CFLAGS) -c $< -o $@

$(USER_DIR)/%_start.o: user/programs/%_start.nasm | $(USER_DIR)
	$(NASM) -f elf64 -g $< -o $@

$(USER_DIR)/%.ll: user/programs/%.v2 user/lib/sys.v2 user/lib/text.v2 | $(USER_DIR)
	$(V2C) --no-red-zone -w "$(V2_WORKSPACE)" -i "$<" -o "$@" > $(USER_DIR)/$*.v2c.log 2>&1 || (tail -40 $(USER_DIR)/$*.v2c.log; exit 1)

$(USER_DIR)/%.v2.o: $(USER_DIR)/%.ll | $(USER_DIR)
	clang $(USER_CFLAGS) -c $< -o $@

$(USER_DIR)/%.elf: $(USER_DIR)/%.v2.o $(USER_DIR)/%_start.o $(USER_DIR)/runtime_syscall.o $(USER_DIR)/runtime_unsafe.o user.ld | $(USER_DIR)
	$(LD_LLD) $(USER_LDFLAGS) -o $@ $(filter-out user.ld,$^)

$(USER_DIR)/%.bin: $(USER_DIR)/%.elf | $(USER_DIR)
	$(OBJCOPY) -O binary $< $@

disk: $(DISK_IMG)

# Every program in USER_PROGRAMS is copied to /BIN/<NAME>.BIN
$(DISK_IMG): $(USER_BINS)
	@mkdir -p $(BUILD)
	rm -f $(DISK_IMG)
	dd if=/dev/zero of=$(DISK_IMG) bs=1M count=$(DISK_SIZE_MB) status=none
	$(MKFS_FAT) -F 32 -s 1 -n CBOS $(DISK_IMG) > /dev/null
	$(MMD) -i $(DISK_IMG) ::/BIN
	for p in $(USER_PROGRAMS); do \
		name=$$(echo $$p | tr a-z A-Z); \
		$(MCOPY) -i $(DISK_IMG) $(USER_DIR)/$$p.bin ::/BIN/$$name.BIN || exit 1; \
	done
	printf 'BEST 0\n' > $(BUILD)/scores.dat
	$(MCOPY) -i $(DISK_IMG) $(BUILD)/scores.dat ::/SCORES.DAT

.PHONY: run
QEMU ?= qemu-system-x86_64
run: limine disk
	$(QEMU) -M q35 -m 512 -cdrom loader/limine/template.iso -boot d \
		-drive if=none,id=cbos_disk,format=raw,file=$(abspath $(DISK_IMG)) \
		-device ide-hd,drive=cbos_disk,bus=ide.0