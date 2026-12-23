/* Increment the per-move counter at +0x1c before multiplying by 20. The first
 * three hits use 20, 40 and 60 power.
 */
effect_triple_axel:
    cmp     r6, #FINAL_EVENT_POWER_BASE
    bne     allow_move_event
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    ldr     r0, [r4, #0x1c]
    add     r0, r0, #1
    str     r0, [r4, #0x1c]
    mov     r1, #20
    mul     r1, r0, r1
    mov     r0, #FINAL_EVAR_POWER
    bl      WRITE_EVENT_FIELD
    b       finish_move_event
