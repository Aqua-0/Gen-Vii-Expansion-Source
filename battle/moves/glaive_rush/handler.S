/* A successful hit opens the vulnerability window. The holder's next action
 * clears it before further accuracy and power checks.
 */
effect_glaive_rush:
    cmp     r6, #FINAL_EVENT_DAMAGE_END_HIT_L1
    beq     1f
    cmp     r6, #FINAL_EVENT_ACTPROC_START
    beq     2f
    cmp     r6, #FINAL_EVENT_SKIP_AVOID_CHECK
    beq     3f
    cmp     r6, #FINAL_EVENT_WAZA_POWER
    bne     finish_move_event
    ldr     r0, [r4, #0x1c]
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, #FINAL_EVAR_DEF
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_move_event
    mov     r0, #EVAR_WAZA_POWER_RATIO
    mov     r1, #0x2000
    bl      SCALE_EVENT_FIELD
    b       finish_move_event
1:
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, #1
    str     r0, [r4, #0x1c]
    str     r0, [r4, #0x34]
    b       finish_move_event
2:
    bl      event_battler_is_move_user
    cmp     r0, #0
    movne   r0, #0
    strne   r0, [r4, #0x1c]
    b       finish_move_event
3:
    ldr     r0, [r4, #0x1c]
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, #FINAL_EVAR_DEF
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_move_event
    mov     r0, #FINAL_EVAR_GEN_FLAG
    mov     r1, #1
    bl      WRITE_EVENT_FIELD
    b       finish_move_event
