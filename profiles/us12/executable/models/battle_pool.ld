create_done = 0x3453b8;
release_done = 0x344814;
create_heap = 0x261724;
destroy_heap = 0x2617b0;
free_array = 0x261278;
SECTIONS {
    .pool_release 0x3447ac : { *(.pool_release) }
    .pool_create 0x345318 : { *(.pool_create) }
    .pool_destroy 0x3453dc : { *(.pool_destroy) }
}
ASSERT(SIZEOF(.pool_release) <= 0x68, "Slot release overflow")
ASSERT(SIZEOF(.pool_create) == 0xa0, "Heap loop size changed")
ASSERT(SIZEOF(.pool_destroy) == 0x5c, "Heap cleanup size changed")
