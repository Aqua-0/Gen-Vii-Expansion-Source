SECTIONS
{
  . = 0x104e8c;
  .text.salt_damage : { *(.text.salt_damage) }
  ASSERT(SIZEOF(.text.salt_damage) == 0x7c, "Salt Cure helper must fit its original slot")
  /DISCARD/ : { *(.ARM.attributes) *(.comment) *(.note*) }
}
