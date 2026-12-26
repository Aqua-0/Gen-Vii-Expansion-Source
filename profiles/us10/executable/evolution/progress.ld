level_passed = 0x3ac898;
level_failed = 0x3ac8a0;
block_a = 0x3ad588;
open_record = 0x22258c;
close_record = 0x222514;
species = 0x3af638;
is_egg = 0x3aedd8;
read_move = 0x3af6c4;
battle_pp_call = 0xeb00845a;
resume_pp = 0x225f98;
current_hp = 0x3aecb4;
max_hp = 0x3aee74;
male_route = 0x3ac688;
female_route = 0x3ac6a0;
read_form = 0x3adf64;
read_level = 0x2238c0;
SECTIONS {
 .pp_site 0x225f94 : { *(.pp_site) }
 .return_site 0x29b998 : { *(.return_site) }
 .step_site 0x35bf98 : { *(.step_site) }
 .text 0x4b9cfc : { *(.text) }
 ASSERT(progress == 0x4b9d6c, "Battle progress address changed")
 .battle_level : { *(.battle_level) }
 ASSERT(. <= 0x4b9e14, "Field code overlaps condition")
 .condition 0x4b9e14 : { *(.condition) }
 .cleanup 0x4b9e4c : { *(.cleanup) }
 .move_use : { *(.move_use) }
 ASSERT(. <= 0x4b9f1c, "Evolution progress overlaps forms")
}
