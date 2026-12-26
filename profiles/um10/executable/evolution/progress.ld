level_passed = 0x3ac8a0;
level_failed = 0x3ac8a8;
block_a = 0x3ad590;
open_record = 0x22258c;
close_record = 0x222514;
species = 0x3af640;
is_egg = 0x3aede0;
read_move = 0x3af6cc;
battle_pp_call = 0xeb00845a;
resume_pp = 0x225f98;
current_hp = 0x3aecbc;
max_hp = 0x3aee7c;
male_route = 0x3ac690;
female_route = 0x3ac6a8;
read_form = 0x3adf6c;
read_level = 0x2238c0;
SECTIONS {
 .pp_site 0x225f94 : { *(.pp_site) }
 .return_site 0x29b99c : { *(.return_site) }
 .step_site 0x35bf9c : { *(.step_site) }
 .text 0x4b9cfc : { *(.text) }
 ASSERT(progress == 0x4b9d6c, "Battle progress address changed")
 .battle_level : { *(.battle_level) }
 ASSERT(. <= 0x4b9e14, "Field code overlaps condition")
 .condition 0x4b9e14 : { *(.condition) }
 .cleanup 0x4b9e4c : { *(.cleanup) }
 .move_use : { *(.move_use) }
 ASSERT(. <= 0x4b9f1c, "Evolution progress overlaps forms")
}
