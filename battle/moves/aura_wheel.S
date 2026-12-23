/* Resolve the user's form during move parameter lookup so the type follows the
 * current form.
 */
effect_aura_wheel:
    cmp     r6, #FINAL_EVENT_WAZA_PARAM
    bne     finish_move_event
    bl      event_battler_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, r5
    mov     r1, r8
    bl      LOOK_UP_BATTLER
    ldrh    r1, [r0, #FINAL_BPP_SPECIES]
    ldr     ip, =877
    cmp     r1, ip
    bne     finish_move_event
    ldrb    r0, [r0, #FINAL_BPP_FORM]
    cmp     r0, #1
    moveq   r1, #FINAL_TYPE_DARK
    movne   r1, #FINAL_TYPE_ELECTRIC
    mov     r0, #FINAL_EVAR_WAZA_TYPE
    bl      WRITE_EVENT_FIELD
    b       finish_move_event
