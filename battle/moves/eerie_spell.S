/* Reuse the PP reduction handler only on the hit event. Ignore the other
 * phases of the move.
 */
field_move_eerie_spell:
    cmp     r6, #EVENT_DAMAGEPROC_END_HIT_L1
    bne     finish_field_move_event
    mov     r0, r4
    mov     r1, r5
    mov     r2, r8
    add     r3, r4, #0x1c
    bl      SPITE_HANDLER
    b       finish_field_move_event
