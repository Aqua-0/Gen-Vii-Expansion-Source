/* ------------------------------------------------------------------------- */
/* HP-cost, stat-source, form-type, and protection mechanics.                 */

effect_clangorous_soul:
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
    mov     r9, r0
    mov     r1, #3
    bl      DIVIDE_MAX_HP
    mov     r10, r0
    rsb     r3, r10, #0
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
    bl      queue_stat_change
    add     r9, r9, #1
    cmp     r9, #6
    blo     2b
    b       finish_move_event
1:
    bl      event_battler_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, r5
    mov     r1, r8
    mov     r2, #3
    bl      effect_hp_above_fraction
    cmp     r0, #0
    bne     finish_move_event
    bl      effect_set_fail
    b       finish_move_event
