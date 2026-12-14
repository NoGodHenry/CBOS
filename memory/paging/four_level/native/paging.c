unsigned long FourLevelPaging_read_root_static_0(void) {
  unsigned long cr3;
  __asm__ volatile ("mov %%cr3, %0" : "=r"(cr3));
  return cr3;
}

void FourLevelPaging_write_root_static_1(unsigned long root) {
  __asm__ volatile ("mov %0, %%cr3" :: "r"(root) : "memory");
}

void FourLevelPaging_invalidate_static_1(unsigned long virtual_address) {
  __asm__ volatile ("invlpg (%0)" :: "r"(virtual_address) : "memory");
}
