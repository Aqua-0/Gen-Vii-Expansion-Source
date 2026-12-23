/*
 * Ceaseless Edge cannot safely reach Spikes by changing the event number of
 * its borrowed move handler: the post-hit factor has already been selected by
 * that point.  Queue the native side-effect command directly after a real hit.
 */
effect_ceaseless_edge:
    cmp     r6, #FINAL_EVENT_DAMAGE_END_HIT
    bne     finish_move_event
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, r8
    bl      FIND_BATTLER_TRAINER
    and     r2, r0, #1
    eor     r2, r2, #1             /* opposing battle side */
    sub     sp, sp, #8
    mov     r0, #1                 /* permanent side-effect continuation */
    str     r0, [sp]
    mov     r0, #0
    str     r0, [sp, #4]
    mov     r0, r5
    mov     r1, r8
    mov     r3, #FINAL_SIDE_SPIKES
    bl      effect_push_side_add
    add     sp, sp, #8
    b       finish_move_event
