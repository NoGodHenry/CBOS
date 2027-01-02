void X86Cpu_native_enable_interrupts_static_0(void) { __asm__ volatile ("sti" ::: "memory"); }
void X86Cpu_native_disable_interrupts_static_0(void) { __asm__ volatile ("cli" ::: "memory"); }

unsigned long X86Cpu_native_save_and_disable_static_0(void) {
  unsigned long flags;
  __asm__ volatile ("pushfq; popq %0; cli" : "=r"(flags) :: "memory");
  return flags;
}

void X86Cpu_native_restore_static_1(unsigned long state) {
  if (state & (1UL << 9)) {
    __asm__ volatile ("sti" ::: "memory");
  }
}

void X86Cpu_native_wait_for_interrupt_static_0(void) {
  __asm__ volatile ("hlt" ::: "memory");
}

void X86Cpu_native_enable_interrupts_and_wait_static_0(void) {
  __asm__ volatile ("sti; hlt" ::: "memory");
}

void X86Cpu_native_halt_static_0(void) {
  __asm__ volatile ("cli" ::: "memory");

  while(1) {
    __asm__ volatile ("hlt");
  }
}

unsigned long X86Cpu_native_fault_address_static_0(void) {
  unsigned long cr2;
  __asm__ volatile ("mov %%cr2, %0" : "=r"(cr2));
  return cr2;
}
