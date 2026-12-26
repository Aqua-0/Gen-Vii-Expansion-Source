set_ability_slot = 0x224880;
read_ability_slot = 0x3ae814;
set_effort = 0x224c0c;
record_block = 0x3ad590;
record_c = 0x3ad694;
refresh_atk = 0x22284c;
refresh_def = 0x222928;
refresh_spa = 0x222d0c;
refresh_spd = 0x222de8;
refresh_spe = 0x222770;
open_record = 0x22258c;
close_record = 0x222514;
SECTIONS {
 .speed 0x2227a4 : { *(.speed) }
 .attack 0x222880 : { *(.attack) }
 .defense 0x22295c : { *(.defense) }
 .sp_attack 0x222d40 : { *(.sp_attack) }
 .sp_defense 0x222e1c : { *(.sp_defense) }
 .nature_modifier 0x2232a4 : { *(.nature_modifier) }
 .read_attack 0x3aef9c : { *(.read_attack) }
 .read_defense 0x3af03c : { *(.read_defense) }
 .read_sp_attack 0x3af0dc : { *(.read_sp_attack) }
 .read_sp_defense 0x3af17c : { *(.read_sp_defense) }
 .read_speed 0x3af21c : { *(.read_speed) }
 .text 0x4b9a00 : { *(.text) }
 ASSERT(. <= 0x4b9aa4, "Training code overlaps evolution checks")
}
