SECTIONS
{
  . = 0x102f3c;
  .text.population_accuracy : { *(.text.population_accuracy) }
  . = 0x103088;
  .text.salt_target : { *(.text.salt_target) }
  /DISCARD/ : { *(.ARM.attributes) *(.comment) *(.note*) }
}
