expanded_ability_protosynthesis:
    b       expanded_ability_drive_full
    nop

expanded_ability_quark_drive:
    b       expanded_ability_drive_full

/*
 * Keep every following frozen cumulative address stable.  The full Drive
 * lifecycle lives in .text.extended_drive after the Good as Gold reserve.
 */
expanded_ability_drive_common:
    .rept   96
    nop
    .endr
