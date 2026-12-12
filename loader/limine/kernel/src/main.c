#include <stdint.h>
#include <stddef.h>
#include <stdbool.h>
#include <limine.h>

#include "memory.h"

__attribute__((used, section(".limine_requests")))
static volatile uint64_t limine_base_revision[] = LIMINE_BASE_REVISION(6);

__attribute__((used, section(".limine_requests")))
static volatile struct limine_framebuffer_request framebuffer_request = {
    .id = LIMINE_FRAMEBUFFER_REQUEST_ID,
    .revision = 0
};

__attribute__((used, section(".limine_requests")))
static volatile struct limine_memmap_request memmap_request = {
    .id = LIMINE_MEMMAP_REQUEST_ID,
    .revision = 0
};

__attribute__((used,section(".limine_requests")))
volatile struct limine_hhdm_request hhdm_request = {
    .id = LIMINE_HHDM_REQUEST_ID,
    .revision = 0
};

__attribute__((used, section(".limine_requests_start")))
static volatile uint64_t limine_requests_start_marker[] = LIMINE_REQUESTS_START_MARKER;

__attribute__((used, section(".limine_requests_end")))
static volatile uint64_t limine_requests_end_marker[] = LIMINE_REQUESTS_END_MARKER;

static void hcf(void) {
    for (;;) {
        asm ("hlt");
    }
}

void LimineLoader_static_load_static_0_(void);
void LimineLoader_post_init_static_0_(void);
void LimineLoader_set_static_framebuffer_static_3_(void*, int, int);
void LimineLoader_set_static_memory_map_static_2_(void*, int);
void LimineLoader_test_static_1_(unsigned long);
void SystemFont_populate_font_static_1_(const char*);

extern const char fontdata_8x16[4096];

extern void LimineLoader_halt_program_static_0() {
    hcf();
}

extern unsigned long LimineLoader_get_hhdm_static_0() {
    if (hhdm_request.response == NULL) {
        hcf();
    }
    if (hhdm_request.response->offset != (hhdm_request.response->offset & ~4095)) {
      hcf();
     }
    return hhdm_request.response->offset;
}

extern unsigned long LimineLoader_get_page_address_static_0() {
  unsigned long cr3;
  asm volatile ("mov %%cr3, %0": "=r"(cr3));
  return (cr3 & ~4095);
}

extern void PML4_flush_paging_static_1(void *page) {
	__asm__ volatile ("invlpg (%0)" :: "r" (page) : "memory");
}

extern void Paging_set_page_address_static_1(unsigned long addr) {
  unsigned long phys_addr = addr;
  __asm__ volatile ("mov %0, %%cr3" :: "r"(phys_addr) : "memory");
}

extern void Unsafe_memory_set_static_3(void* ptr, unsigned char value, unsigned long length) {
  memset(ptr, value, length);
}

extern void Unsafe_memory_copy_static_3(void* destination, void* source, unsigned long length) {
  memcpy(destination, source, length);
}

//void BumpPhysicalMemoryManager_print_num_static_1(long);
extern void BumpPhysicalMemoryManager_pointer_print_static_1(void* address) {
  //BumpPhysicalMemoryManager_print_num_static_1((long) address) ;
}

void kmain(void) {
    if (LIMINE_BASE_REVISION_SUPPORTED(limine_base_revision) == false) {
        hcf();
    }

    if (framebuffer_request.response == NULL
     || framebuffer_request.response->framebuffer_count < 1) {
        hcf();
    }

    SystemFont_populate_font_static_1_(fontdata_8x16);

    LimineLoader_static_load_static_0_();

    for (uint64_t i = 0; i < framebuffer_request.response->framebuffer_count; i++) {
        struct limine_framebuffer *framebuffer = framebuffer_request.response->framebuffers[i];

        if (framebuffer->memory_model != LIMINE_FRAMEBUFFER_RGB || framebuffer->bpp != 32) {
            hcf();
        }

        LimineLoader_set_static_framebuffer_static_3_(framebuffer->address, framebuffer->width, framebuffer->height);
    }

    if (memmap_request.response->entry_count == 0)
      hcf();

    LimineLoader_set_static_memory_map_static_2_(memmap_request.response->entries, memmap_request.response->entry_count);

    LimineLoader_post_init_static_0_();

    //LimineLoader_test_static_1(hhdm_request.response->offset);
    //LimineLoader_test_static_1(hhdm_request.response->offset & ~4095);

    hcf();
}
