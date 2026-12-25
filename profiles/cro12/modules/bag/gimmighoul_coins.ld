SECTIONS
{
  . = 0x00015e40;
  .text : ALIGN(4)
  {
    *(.text)
  }
}
ASSERT(. <= 0x16000, "Coin handler overlaps fusion code")
