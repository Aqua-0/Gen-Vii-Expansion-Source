.section .p113dd4,"ax"
    cmpne r0, #2    @ Quark Drive and Protosynthesis
.section .p113dd8,"ax"
    lsleq sl, r0, #1    @ Quark Drive and Protosynthesis
.section .p113ddc,"ax"
    subeq sl, sl, #1    @ Quark Drive and Protosynthesis
.section .p113e04,"ax"
    cmpne r0, #2    @ Quark Drive and Protosynthesis
.section .p113e08,"ax"
    lsleq sl, r0, #1    @ Quark Drive and Protosynthesis
.section .p113e0c,"ax"
    .inst 0xe320f000 @ ARM hint NOP    @ Quark Drive and Protosynthesis
.section .p113e44,"ax"
    b PATCH_UNIFIED_EXPANDED_ABILITY_DRIVE_RECONCILE    @ unified_expanded_ability_drive_reconcile
.section .p113f08,"ax"
    b PATCH_UNIFIED_EXPANDED_ABILITY_DRIVE_ACTIVATE    @ unified_expanded_ability_drive_activate
