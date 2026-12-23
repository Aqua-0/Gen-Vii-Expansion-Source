/* ------------------------------------------------------------------------- */
/* Persistent trapping and setup moves.                                      */

effect_jaw_lock:
    cmp     r6, #FINAL_EVENT_DAMAGE_END_HIT
    bne     finish_move_event
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, #FINAL_EVAR_DEF
    bl      READ_EVENT_FIELD
    str     r0, [r4, #0x1c]        /* target */
    mov     r9, r0
    mov     r0, #1
    str     r0, [r4, #0x20]        /* active */
    str     r0, [r4, #0x34]        /* stick */
    mov     r0, r5
    mov     r1, r8
    mov     r2, r9
    mov     r3, r8
    bl      effect_push_trap
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    mov     r3, r9
    bl      effect_push_trap
    b       finish_move_event
