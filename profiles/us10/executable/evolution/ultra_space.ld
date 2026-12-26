check_known_move = 0x3ac64c;
SECTIONS {
 .ultra_space 0x3ac8b0 : { *(.ultra_space) }
 .text 0x4b9b28 : { *(.text) }
 ASSERT(. <= 0x4b9b40, "Ultra Space code overlaps icons")
}
