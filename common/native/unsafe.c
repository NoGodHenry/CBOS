void Unsafe_write32_static_2(unsigned int* addr, unsigned int val) {
  *addr = val;
}

void Unsafe_write8_static_2(unsigned char* addr, unsigned char val) {
  *addr = val;
}

void Unsafe_write64_static_2(unsigned long* addr, unsigned long val) {
  *addr = val;
}

void Unsafe_write16_static_2(unsigned short* addr, unsigned short val) {
  *addr = val;
}

unsigned long Unsafe_read64_static_1(unsigned long* addr) {
  return *addr;
}

unsigned int Unsafe_read32_static_1(unsigned int* addr) {
  return *addr;
}

unsigned char Unsafe_read8_static_1(unsigned char* addr) {
  return *addr;
}

unsigned short Unsafe_read16_static_1(unsigned short* addr) {
  return *addr;
}
