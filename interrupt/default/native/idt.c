extern const unsigned long interrupt_stub_table[256];

struct __attribute__((packed)) idt_register {
  unsigned short limit;
  unsigned long base;
};

unsigned long DefaultInterruptTable_stub_address_static_1(unsigned long vector) {
  if (vector >= 256) {
    return 0;
  }

  return interrupt_stub_table[vector];
}

void DefaultInterruptTable_load_static_2(unsigned long base, unsigned long limit) {
  struct idt_register idtr = (struct idt_register) {
    .limit = (unsigned short) limit,
    .base = base
  };

  __asm__ volatile ("lidt %0" :: "m"(idtr) : "memory");
}
