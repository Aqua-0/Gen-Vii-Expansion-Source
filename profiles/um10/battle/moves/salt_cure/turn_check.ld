SECTIONS
{
  . = 0x10309c;
  .text.salt_turncheck_entry : { *(.text.salt_turncheck_entry) }
  . = 0x10f000;
  .text.salt_turncheck_gate : { *(.text.salt_turncheck_gate) }
  ASSERT(SIZEOF(.text.salt_turncheck_entry) == 4, "entry must be one branch")
  ASSERT(SIZEOF(.text.salt_turncheck_gate) == 32, "gate must fit verified reserve")
  /DISCARD/ : { *(.ARM.attributes) *(.comment) *(.note*) }
}
