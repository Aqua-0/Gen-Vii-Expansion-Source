level_passed = 0x3ac8a0;
level_failed = 0x3ac8a8;
check_known_move = 0x3ac654;
trade_passed = 0x3ac2a4;
trade_next = 0x3ac28c;
read_constant = 0x3ad21c;
read_nature = 0x3aca28;
read_level = 0x2238c0;
check_progress = 0x4b9e14;
SECTIONS {
 .trade_branch 0x3ac1c8 : { *(.trade_branch) }
 .level_branch 0x3ac40c : { *(.level_branch) }
 .text 0x24db4 : { *(.text) }
 ASSERT(. <= 0x24e00, "Evolution checks exceed alignment padding")
 .branches 0x2b3c0 : { *(.branches) }
 ASSERT(. <= 0x2b400, "Evolution branches exceed alignment padding")
}
