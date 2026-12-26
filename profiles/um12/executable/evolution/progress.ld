level_passed = 0x3ae448;
level_failed = 0x3ae450;
block_a = 0x3af138;
open_record = 0x222cb0;
close_record = 0x222c38;
species = 0x3b11e8;
is_egg = 0x3b0988;
read_move = 0x3b1274;
battle_pp_call = 0xeb0083f0;
resume_pp = 0x2266bc;
current_hp = 0x3b0864;
max_hp = 0x3b0a24;
male_route = 0x3ae238;
female_route = 0x3ae250;
read_form = 0x3afb14;
read_level = 0x223fe4;
SECTIONS {
 .pp_site 0x2266b8 : { *(.pp_site) }
 .return_site 0x29cd4c : { *(.return_site) }
 .step_site 0x35daf4 : { *(.step_site) }
 .text 0x4bbcfc : { *(.text) }
 ASSERT(progress == 0x4bbd6c, "Battle progress address changed")
 .battle_level : { *(.battle_level) }
 ASSERT(. <= 0x4bbe14, "Field code overlaps condition")
 .condition 0x4bbe14 : { *(.condition) }
 .cleanup 0x4bbe4c : { *(.cleanup) }
 .move_use : { *(.move_use) }
 ASSERT(. <= 0x4bbf1c, "Evolution progress overlaps forms")
}
