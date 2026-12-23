/* Read the copied ability once and retain it while queuing the message and
 * recipient changes.
 */
unified_doodle_ability:
    push    {r4, r5, r6, r7, r8, r9, lr}
    sub     sp, sp, #4
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    mov     r0, r4
    mov     r1, #FINAL_HANDEX_CHANGE_ABILITY
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r1, r0
    mov     r0, #0
    strb    r0, [r1, #4]
    strh    r7, [r1, #6]
    strb    r6, [r1, #8]
    strb    r0, [r1, #9]
    strb    r0, [r1, #10]
    mov r8,r1
    mov r0,#FINAL_EVAR_TARGET1
    bl READ_EVENT_FIELD
    mov r9,r0
    mov r1,r8
    mov r8,r1
    add r0,r8,#12
    ldr r1,=MSG_doodle
    mov r2,r5
    mov r3,r9
    mov ip,r7
    bl unified_init_message
    mov r1,r8
    mov     r0, r4
    bl      COMMIT_BATTLE_EFFECT
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, r8, r9, pc}



.ltorg

unified_effect_doodle:
    cmp     r6, #FINAL_EVENT_UNCATEGORIZE
    bne     finish_move_event
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, #FINAL_EVAR_TARGET1
    bl      READ_EVENT_FIELD
    mov     r1, r0
    mov     r0, r5
    bl      LOOK_UP_BATTLER
    mov     r1, #FINAL_BPP_ABILITY_EFFECTIVE
    bl      READ_BATTLER_FIELD
    mov     r11, r0
    cmp     r11, #0
    beq     finish_move_event
    mov     r9, #0
1:
    cmp     r9, #24
    bhs     finish_move_event
    mov     r0, r5
    mov     r1, r9
    bl      find_active_battler
    cmp     r0, #0
    beq     2f
    ldr     r0, [r5, #4]
    mov     r1, r8
    mov     r2, r9
    bl      ARE_ALLIES
    cmp     r0, #0
    beq     2f
    mov     r0, r5
    mov     r1, r8
    mov     r2, r9
    mov     r3, r11
    bl      unified_doodle_ability
2:
    add     r9, r9, #1
    b       1b


.ltorg
