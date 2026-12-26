training_api = 0x124d10;
SECTIONS {
 .text 0x17000 : { *(.text) }
 ASSERT(. <= 0x18000, "Bag training menu overflow")
}
