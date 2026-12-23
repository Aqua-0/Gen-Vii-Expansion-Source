/* Require a previous selection and a zero consecutive-use counter before
 * doubling power.
 */
effect_temper_flare:
    cmp     r6, #FINAL_EVENT_WAZA_POWER
    bne     finish_move_event
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, r5
    mov     r1, r8
    bl      LOOK_UP_BATTLER
    add     r0, r0, #0x200
    ldrh    r1, [r0, #(FINAL_BPP_PREV_SELECTED - 0x200)]
    cmp     r1, #0
    beq     finish_move_event
    ldrb    r0, [r0, #(FINAL_BPP_CONSEC_COUNTER - 0x200)]
    cmp     r0, #0
    bne     finish_move_event
    mov     r0, #EVAR_WAZA_POWER_RATIO
    mov     r1, #0x2000
    bl      SCALE_EVENT_FIELD
    b       finish_move_event
