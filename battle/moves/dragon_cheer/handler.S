/* Inspect each target's types separately. The critical stage bonus can differ
 * between recipients.
 */
effect_dragon_cheer:
    cmp     r6, #FINAL_EVENT_UNCATEGORIZE
    bne     finish_move_event
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, #FINAL_EVAR_TARGET_COUNT
    bl      READ_EVENT_FIELD
    mov     r9, r0
    mov     r10, #0
1:
    cmp     r10, r9
    bhs     finish_move_event
    add     r0, r10, #FINAL_EVAR_TARGET1
    bl      READ_EVENT_FIELD
    mov     r11, r0
    mov     r0, r5
    mov     r1, r11
    bl      LOOK_UP_BATTLER
    mov     r2, r0
    bl      READ_BATTLER_TYPE
    and     r1, r0, #0x1f
    mov     r3, r0, lsr #5
    and     r3, r3, #0x1f
    mov     r0, #1
    cmp     r1, #FINAL_TYPE_DRAGON
    cmpne   r3, #FINAL_TYPE_DRAGON
    moveq   r0, #2
    mov     r3, r0
    mov     r0, r5
    mov     r1, r8
    mov     r2, r11
    bl      effect_push_crit_rank
    add     r10, r10, #1
    b       1b
