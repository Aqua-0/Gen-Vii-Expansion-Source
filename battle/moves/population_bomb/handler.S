/* The hit count and base power arrive in separate events. Set ten hits and 20
 * power independently.
 */
effect_population_bomb:
    cmp     r6, #FINAL_EVENT_HIT_COUNT
    beq     1f
    cmp     r6, #FINAL_EVENT_POWER_BASE
    bne     allow_move_event
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, #FINAL_EVAR_POWER
    mov     r1, #20
    bl      WRITE_EVENT_FIELD
    b       finish_move_event
1:
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, #FINAL_EVAR_HIT_CURRENT
    mov     r1, #10
    bl      WRITE_EVENT_FIELD
    b       finish_move_event
