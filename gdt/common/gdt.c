
void GlobalDescriptorTableRegistry_set_gdtr_static_1(void* ptr) {
  asm volatile ("lgdt %0" :: "m"(ptr));
}