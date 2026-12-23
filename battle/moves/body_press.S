/* Replace the attack input with the user's Defense during the power
 * calculation. The stored Attack stat stays unchanged.
 */
effect_body_press:
    cmp     r6, #FINAL_EVENT_ATK_POWER
    bne     finish_move_event
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, r5
    mov     r1, r8
    bl      LOOK_UP_BATTLER
    mov     r1, #FINAL_BPP_DEF_VALUE
    bl      READ_BATTLER_FIELD
    mov     r1, r0
    mov     r0, #FINAL_EVAR_POWER
    bl      WRITE_EVENT_FIELD
    b       finish_move_event
