level_passed = 0x3ac898;
level_failed = 0x3ac8a0;
check_known_move = 0x3ac64c;
trade_passed = 0x3ac29c;
trade_next = 0x3ac284;
read_constant = 0x3ad214;
read_nature = 0x3aca20;
read_level = 0x2238c0;
check_progress = 0x4b9e14;
SECTIONS {
 .trade_branch 0x3ac1c0 : { *(.trade_branch) }
 .level_branch 0x3ac404 : { *(.level_branch) }
 .text 0x24db4 : { *(.text) }
 ASSERT(. <= 0x24e00, "Evolution checks exceed alignment padding")
 .branches 0x2b3c0 : { *(.branches) }
 ASSERT(. <= 0x2b400, "Evolution branches exceed alignment padding")
}
