/* Check for more than half HP before execution. On success charge half max HP
 * and queue two stages for stat IDs 1, 3 and 5.
 */
effect_fillet_away:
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
    mov     r1, #2
    bl      DIVIDE_MAX_HP
    rsb     r3, r0, #0
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    bl      queue_hp_change
    mov     r9, #1
2:
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    mov     r3, r9
    mov     r10, #2
    str     r10, [sp]
    bl      queue_stat_change_with_stack_amount
    add     r9, r9, #2
    cmp     r9, #6
    blo     2b
    b       finish_move_event
1:
    bl      event_battler_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, r5
    mov     r1, r8
    mov     r2, #2
    bl      effect_hp_above_fraction
    cmp     r0, #0
    bne     finish_move_event
    bl      effect_set_fail
    b       finish_move_event
effect_mid_pool_2:
    .ltorg
