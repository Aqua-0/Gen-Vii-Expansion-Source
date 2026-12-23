/* The user owns the swap. Run it once at execution and let the helper handle
 * both sides.
 */
effect_court_change:
    cmp     r6, #FINAL_EVENT_UNCATEGORIZE
    bne     finish_move_event
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r9, #0
1:
    mov     r0, r5
    mov     r1, r8
    mov     r2, r9
    bl      effect_court_swap_effect
    add     r9, r9, #1
    cmp     r9, #FINAL_SIDE_EFFECT_COUNT
    blo     1b
    b       finish_move_event
