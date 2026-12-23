/* Ignore knockouts and hits that leave the holder above half HP. Add this
 * hit's damage back to the remaining HP to check that the holder started
 * above the threshold.
 */
check_anger_shell_hp_crossing:
    mov r0,r5
    mov r1,r8
    bl LOOK_UP_BATTLER
    mov r9,r0
    mov r1,#13
    bl READ_BATTLER_FIELD
    movs r10,r0
    beq PATCH_FINISH_ABILITY_EVENT
    mov r0,r9
    mov r1,#2
    bl DIVIDE_MAX_HP
    cmp r10,r0
    bhi PATCH_FINISH_ABILITY_EVENT
    mov r9,r0
    mov r0,#54
    bl READ_EVENT_FIELD
    add r0,r0,r10
    cmp r0,r9
    bhi BATTLE_TARGET_111BE4
    b PATCH_FINISH_ABILITY_EVENT
