typedef struct __attribute__((packed)) {
  unsigned short limit;
  unsigned long base;
} gdtr_t;

void GlobalDescriptorTableRegistry_set_gdtr_static_1(void* ptr) {
  asm volatile ("lgdt %0" :: "m"(*(gdtr_t*)ptr));
}