SECTIONS
{
  . = 0x103f3c;
  .text.population_accuracy : { *(.text.population_accuracy) }
  . = 0x104088;
  .text.salt_target : { *(.text.salt_target) }
  /DISCARD/ : { *(.ARM.attributes) *(.comment) *(.note*) }
}
