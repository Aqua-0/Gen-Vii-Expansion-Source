SECTIONS
{
  . = 0x102630;
  .text.ceaseless_entry : { *(.text.ceaseless_entry) }
  . = 0x10f080;
  .text.ceaseless_helper : { *(.text.ceaseless_helper) }
  ASSERT(SIZEOF(.text.ceaseless_entry) == 4, "entry size")
  ASSERT(SIZEOF(.text.ceaseless_helper) == 120, "helper size")
  /DISCARD/ : { *(.ARM.attributes) *(.comment) *(.note*) }
}
