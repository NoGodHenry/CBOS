void LegacyPic_disable_local_apic_static_0(void) {
  unsigned int low, high;
  __asm__ volatile ("rdmsr" : "=a"(low), "=d"(high) : "c"(0x1B));

  low = low & ~(1U << 11);

  __asm__ volatile ("wrmsr" :: "a"(low), "d"(high), "c"(0x1B));
}
