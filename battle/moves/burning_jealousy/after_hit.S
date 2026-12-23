/*
 * Burning Jealousy uses the ordinary burn record.  The move factor only
 * cancels its chance when this target does not satisfy the rank condition.
 */
after_hit_burning_jealousy:
    cmp     r6, #RUNTIME_EVENT_WAZA_SICK
    bne     runtime_post_hit_suppress
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     runtime_post_hit_suppress
    mov     r0, #FINAL_EVAR_DEF
    bl      READ_EVENT_FIELD
    mov     r1, r0
    mov     r0, r5
    bl      LOOK_UP_BATTLER
    bl      effect_any_rank_above
    cmp     r0, #0
    bne     runtime_post_hit_suppress
    mov     r0, #RUNTIME_EVAR_CHANCE
    mov     r1, #0
    bl      WRITE_EVENT_FIELD
    b       runtime_post_hit_suppress
