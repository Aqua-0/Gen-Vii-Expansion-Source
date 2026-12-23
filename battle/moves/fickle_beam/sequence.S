/* The boosted path requests phase 1. Only that phase of move 907 selects
 * sequence 1404.
 */

activate_fickle_beam_boost:
    bl PATCH_DOUBLE_MOVE_POWER
    mov r0,r5
    mov r1,#1
    bl BATTLE_TARGET_060734
    b BATTLE_TARGET_11A5CC
select_fickle_beam_sequence:
    ldr ip,=907
    cmp r1,ip
    cmpeq r2,#1
    bne BATTLE_TARGET_119740
    ldr r0,=1404
    bx lr
.ltorg
