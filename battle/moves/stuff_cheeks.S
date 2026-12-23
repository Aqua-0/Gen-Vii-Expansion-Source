/* Check for a berry before execution. Consume and activate the berry before
 * queuing the Defense boost.
 */
effect_stuff_cheeks:
    cmp     r6, #FINAL_EVENT_EXEC_CHECK3
    beq     1f
    cmp     r6, #FINAL_EVENT_UNCATEGORIZE
    bne     finish_move_event
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, r5
    mov     r1, r8
    bl      LOOK_UP_BATTLER
    ldrh    r3, [r0, #FINAL_BPP_ITEM]
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    bl      effect_consume_and_activate_berry
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    mov     r3, #FINAL_BPP_DEF_RANK
    mov     r9, #2
    str     r9, [sp]
    bl      queue_stat_change_with_stack_amount
    b       finish_move_event
1:
    bl      event_battler_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, r5
    mov     r1, r8
    bl      LOOK_UP_BATTLER
    ldrh    r0, [r0, #FINAL_BPP_ITEM]
    bl      effect_is_berry
    cmp     r0, #0
    bne     finish_move_event
    bl      effect_set_fail
    b       finish_move_event
