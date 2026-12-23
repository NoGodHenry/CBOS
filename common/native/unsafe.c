void Unsafe_write32_static_2(int* addr, unsigned int val) {
  *addr = val;
}

void Unsafe_write64_static_2(long* addr, unsigned long val) {
  *addr = val;
}

unsigned long Unsafe_read64_static_1(long* addr) {
  return *addr;
}

unsigned int Unsafe_read32_static_1(int* addr) {
  return *addr;
}
