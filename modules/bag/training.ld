training_api = 0x5b9a00;
SECTIONS {
 .text 0x17000 : { *(.text) }
 ASSERT(. <= 0x18000, "Bag training menu overflow")
}
