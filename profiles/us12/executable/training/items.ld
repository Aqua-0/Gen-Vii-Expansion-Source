set_ability_slot = 0x224fa4;
read_ability_slot = 0x3b03bc;
set_effort = 0x225330;
record_block = 0x3af138;
record_c = 0x3af23c;
refresh_atk = 0x222f70;
refresh_def = 0x22304c;
refresh_spa = 0x223430;
refresh_spd = 0x22350c;
refresh_spe = 0x222e94;
open_record = 0x222cb0;
close_record = 0x222c38;
SECTIONS {
 .speed 0x222ec8 : { *(.speed) }
 .attack 0x222fa4 : { *(.attack) }
 .defense 0x223080 : { *(.defense) }
 .sp_attack 0x223464 : { *(.sp_attack) }
 .sp_defense 0x223540 : { *(.sp_defense) }
 .nature_modifier 0x2239c8 : { *(.nature_modifier) }
 .read_attack 0x3b0b44 : { *(.read_attack) }
 .read_defense 0x3b0be4 : { *(.read_defense) }
 .read_sp_attack 0x3b0c84 : { *(.read_sp_attack) }
 .read_sp_defense 0x3b0d24 : { *(.read_sp_defense) }
 .read_speed 0x3b0dc4 : { *(.read_speed) }
 .text 0x4bba00 : { *(.text) }
 ASSERT(. <= 0x4bbaa4, "Training code overlaps evolution checks")
}
