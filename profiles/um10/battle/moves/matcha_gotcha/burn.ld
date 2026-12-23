SECTIONS
{
  . = 0x23f64;
  .text.matcha_entry : { *(.text.matcha_entry) }
  . = 0x10f040;
  .text.matcha_gate : { *(.text.matcha_gate) }
  ASSERT(SIZEOF(.text.matcha_entry) == 4, "entry must fit original instruction")
  ASSERT(SIZEOF(.text.matcha_gate) == 24, "gate must fit verified reserve")
  /DISCARD/ : { *(.ARM.attributes) *(.comment) *(.note*) }
}
