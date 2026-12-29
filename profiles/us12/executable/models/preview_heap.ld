allocate_aligned = 0x8898;
SECTIONS {
    .preview_alloc 0x319c0 : { *(.preview_alloc) }
    ASSERT(. <= 0x31a00, "Preview allocation code exceeds alignment padding")
    .preview_site 0x261710 : { *(.preview_site) }
    ASSERT(SIZEOF(.preview_site) == 4, "Expected one branch")
}
