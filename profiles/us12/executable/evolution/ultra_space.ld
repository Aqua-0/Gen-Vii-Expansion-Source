check_known_move = 0x3ae1fc;
SECTIONS {
 .ultra_space 0x3ae460 : { *(.ultra_space) }
 .text 0x4bbb28 : { *(.text) }
 ASSERT(. <= 0x4bbb40, "Ultra Space code overlaps icons")
}
