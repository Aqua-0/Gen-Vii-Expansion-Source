/* Use the same fainted party member for both the revival command and the
 * announcement.
 */
unified_effect_revival_blessing:
    cmp     r6, #FINAL_EVENT_EXEC_CHECK3
    beq     1f
    cmp     r6, #FINAL_EVENT_UNCATEGORIZE
    bne     finish_move_event
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    bl      find_first_fainted_ally
    cmp     r0, #24
    bhs     finish_move_event
    mov     r9, r0
    mov     r0, r5
    mov     r1, r9
    bl      find_battler_including_bench
    mov     r1, #2
    bl      DIVIDE_MAX_HP
    mov     r10, r0
    mov     r0, r5
    mov     r1, #FINAL_HANDEX_RELIVE
    mov     r2, r8
    bl      BEGIN_BATTLE_EFFECT
    mov     r1, r0
    strb    r9, [r1, #4]
    strh    r10, [r1, #6]
    mov r11,r1
    add r0,r11,#8
    ldr r1,=MSG_revive
    mov r2,r9
    mov r3,#0
    mov ip,#0
    bl unified_init_message
    mov r1,r11
    mov r0,r5
    bl COMMIT_BATTLE_EFFECT
    b       finish_move_event
1:
    bl      event_battler_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    bl      find_first_fainted_ally
    cmp     r0, #24
    blo     finish_move_event
    bl      effect_set_fail
    b       finish_move_event


.ltorg
