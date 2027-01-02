unsigned char X86PortIo_native_read8_static_1(unsigned short port) {
  unsigned char v;
  __asm__ volatile ("inb %1, %0" : "=a"(v) : "Nd"(port));
  return v;
}

unsigned short X86PortIo_native_read16_static_1(unsigned short port) {
  unsigned short v;
  __asm__ volatile ("inw %1, %0" : "=a"(v) : "Nd"(port));
  return v;
}

unsigned int X86PortIo_native_read32_static_1(unsigned short port) {
  unsigned int v;
  __asm__ volatile ("inl %1, %0" : "=a"(v) : "Nd"(port));
  return v;
}

void X86PortIo_native_write8_static_2(unsigned short port, unsigned char v) {
  __asm__ volatile ("outb %0, %1" :: "a"(v), "Nd"(port));
}

void X86PortIo_native_write16_static_2(unsigned short port, unsigned short v) {
  __asm__ volatile ("outw %0, %1" :: "a"(v), "Nd"(port));
}

void X86PortIo_native_write32_static_2(unsigned short port, unsigned int v) {
  __asm__ volatile ("outl %0, %1" :: "a"(v), "Nd"(port));
}
