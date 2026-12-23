SECTIONS {
  /* Direct file offset in code.bin. Keep the next instruction intact. */
  .thin_outlines 0x32e4a8 : { *(.thin_outlines) }
  ASSERT(SIZEOF(.thin_outlines) == 40, "Expected ten ARM instructions")
}
