level_passed = 0x3ae448;
level_failed = 0x3ae450;
check_known_move = 0x3ae1fc;
trade_passed = 0x3ade4c;
trade_next = 0x3ade34;
read_constant = 0x3aedc4;
read_nature = 0x3ae5d0;
read_level = 0x223fe4;
check_progress = 0x4bbe14;
SECTIONS {
 .trade_branch 0x3add70 : { *(.trade_branch) }
 .level_branch 0x3adfb4 : { *(.level_branch) }
 .text 0x4bbaa4 : { *(.text) }
 ASSERT(. <= 0x4bbb28, "Evolution checks overlap Ultra Space")
}
