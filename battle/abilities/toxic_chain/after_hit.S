/* Toxic Chain badly poisons the actual struck target, never the user. */
after_hit_toxic_chain:
    cmp     r6, #FINAL_EVENT_DAMAGE_END_HIT
    bne     runtime_post_hit_suppress
    bl      attacker_is_ability_holder
    cmp     r0, #0
    beq     runtime_post_hit_suppress
    mov     r0, #FINAL_EVAR_TARGET1
    bl      READ_EVENT_FIELD
    mov     r9, r0
    cmp     r9, r8
    beq     runtime_post_hit_suppress
    mov     r0, #100
    bl      ROLL_BELOW
    cmp     r0, #30
    bhs     runtime_post_hit_suppress
    mov     r10, r8, lsl #3
    orr     r10, r10, #1
    orr     r10, r10, #0x0f00
    mov     r0, r5
    mov     r1, #HANDEX_TOKWIN_IN
    mov     r2, r8
    bl      RUN_BATTLE_EFFECT
    mov     r0, r5
    mov     r1, r8
    mov     r2, r9
    mov     r3, #REM_SICK_POISON
    str     r10, [sp]
    bl      queue_status_with_data
    mov     r0, r5
    mov     r1, #HANDEX_TOKWIN_OUT
    mov     r2, r8
    bl      RUN_BATTLE_EFFECT
    b       runtime_post_hit_suppress
