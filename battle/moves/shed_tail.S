/* Check eligibility before creating the substitute. The HP cost uses the
 * user's maximum HP.
 */
effect_shed_tail:
    cmp     r6, #FINAL_EVENT_EXEC_CHECK3
    beq     1f
    cmp     r6, #FINAL_EVENT_UNCATEGORIZE
    bne     allow_move_event
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, r5
    mov     r1, r8
    bl      LOOK_UP_BATTLER
    mov     r9, r0
    mov     r0, r5
    mov     r1, r9
    bl      CREATE_SUBSTITUTE
shed_tail_substitute_return:
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, r9
    mov     r1, #4
    bl      DIVIDE_MAX_HP
    rsb     r3, r0, #0
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    bl      queue_hp_change
    b       allow_move_event
1:
    bl      event_battler_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, r5
    mov     r1, r8
    bl      LOOK_UP_BATTLER
    mov     r9, r0
    bl      HAS_SUBSTITUTE
    cmp     r0, #0
    bne     2f
    mov     r0, r5
    mov     r1, r8
    mov     r2, #2
    bl      effect_hp_above_fraction
    cmp     r0, #0
    beq     2f
    mov     r0, r5
    mov     r1, r8
    bl      HAS_SWITCH_TARGET
    cmp     r0, #0
    bne     finish_move_event
2:
    bl      effect_set_fail
    b       finish_move_event
