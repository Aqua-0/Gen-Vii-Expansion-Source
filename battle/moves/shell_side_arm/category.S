/* Compare Attack times the target's Special Defense with Special Attack times
 * its Defense. Cross multiplication avoids rounding. Roll only on a tie.
 */
/* Use the selected defender before publishing damage category and contact. */
choose_shell_side_arm_category:
    ldrh r0,[r4]
    ldr ip,=801
    cmp r0,ip
    bne shell_exit
    push {r5-r8,ip,lr}
    mov r0,r8
    mov r1,#8
    bl READ_BATTLER_FIELD
    mov r5,r0
    ldr r0,[sp,#44]
    mov r1,#11
    bl READ_BATTLER_FIELD
    mul r6,r5,r0
    mov r0,r8
    mov r1,#10
    bl READ_BATTLER_FIELD
    mov r5,r0
    ldr r0,[sp,#44]
    mov r1,#9
    bl READ_BATTLER_FIELD
    mul r7,r5,r0
    cmp r6,r7
    bhi shell_side_arm_physical
    blo shell_side_arm_special
    mov r0,#2
    bl ROLL_BELOW
    cmp r0,#0
    beq shell_side_arm_special
shell_side_arm_physical:
    mov r0,#1
    mov r1,#1
    b set_kind
shell_side_arm_special:
    mov r0,#2
    mov r1,#0
set_kind:
    strb r0,[r4,#7]
    strb r1,[r4,#8]
    pop {r5-r8,ip,lr}
shell_exit:
    ldrsb r1,[r4,#8]
    b BATTLE_TARGET_01870C

/* Do not inherit Photon Geyser's ability bypass. */
shell_events:
    cmp r6,#123
    bne PATCH_FINISH_MOVE_EVENT
    mov r0,#18
    bl READ_EVENT_FIELD
    cmp r0,r7
    bne PATCH_FINISH_MOVE_EVENT
    mov r0,#4
    bl READ_EVENT_FIELD
    mov r1,r0
    mov r0,r5
    bl LOOK_UP_BATTLER
    mov r1,#17
    bl READ_BATTLER_FIELD
    cmp r0,#19
    bne PATCH_FINISH_MOVE_EVENT
    mov r0,r5
    mov r1,r8
    bl LOOK_UP_BATTLER
    mov r1,#17
    bl READ_BATTLER_FIELD
    cmp r0,#104
    cmpne r0,#163
    cmpne r0,#164
    beq PATCH_FINISH_MOVE_EVENT
    mov r0,#70
    mov r1,#1
    bl WRITE_EVENT_FIELD
    b PATCH_FINISH_MOVE_EVENT
