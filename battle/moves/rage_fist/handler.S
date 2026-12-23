/* Clamp the counter at six before computing 50 × (counter + 1), for
 * a maximum of 350 power.
 */
effect_rage_fist:
    cmp     r6, #FINAL_EVENT_WAZA_PARAM
    beq     1f
    cmp     r6, #FINAL_EVENT_DAMAGE_END_HIT
    beq     2f
    cmp     r6, #FINAL_EVENT_POWER_BASE
    bne     finish_move_event
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    ldr     r0, [r4, #0x1c]
    cmp     r0, #6
    movhi   r0, #6
    add     r0, r0, #1
    mov     r1, #50
    mul     r1, r0, r1
    mov     r0, #FINAL_EVAR_POWER
    bl      WRITE_EVENT_FIELD
    b       finish_move_event
1:
    bl      event_battler_is_move_user
    cmp     r0, #0
    movne   r0, #1
    strne   r0, [r4, #0x34]
    b       finish_move_event
2:
    mov     r0, #FINAL_EVAR_DEF
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_move_event
    ldr     r0, [r4, #0x1c]
    cmp     r0, #6
    addlo   r0, r0, #1
    strlo   r0, [r4, #0x1c]
    b       finish_move_event
