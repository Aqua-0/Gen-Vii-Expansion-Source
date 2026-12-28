create_done = 0x3453bc;
release_done = 0x344818;
create_heap = 0x261724;
destroy_heap = 0x2617b0;
free_array = 0x261278;
SECTIONS {
    .pool_release 0x3447b0 : { *(.pool_release) }
    .pool_create 0x34531c : { *(.pool_create) }
    .pool_destroy 0x3453e0 : { *(.pool_destroy) }
}
ASSERT(SIZEOF(.pool_release) <= 0x68, "Slot release overflow")
ASSERT(SIZEOF(.pool_create) == 0xa0, "Heap loop size changed")
ASSERT(SIZEOF(.pool_destroy) == 0x5c, "Heap cleanup size changed")
