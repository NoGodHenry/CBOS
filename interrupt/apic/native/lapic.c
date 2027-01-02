unsigned long Lapic_physical_base_static_0(void) {
  unsigned int low, high;
  __asm__ volatile ("rdmsr" : "=a"(low), "=d"(high) : "c"(0x1B));
  return (((unsigned long)high << 32) | low) & 0x000FFFFFFFFFF000UL;
}