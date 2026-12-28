create_done = 0x34392c;
release_done = 0x342de4;
create_heap = 0x26082c;
destroy_heap = 0x2608b8;
free_array = 0x260380;
SECTIONS {
    .pool_release 0x342d7c : { *(.pool_release) }
    .pool_create 0x34388c : { *(.pool_create) }
    .pool_destroy 0x343950 : { *(.pool_destroy) }
}
ASSERT(SIZEOF(.pool_release) <= 0x68, "Slot release overflow")
ASSERT(SIZEOF(.pool_create) == 0xa0, "Heap loop size changed")
ASSERT(SIZEOF(.pool_destroy) == 0x5c, "Heap cleanup size changed")
