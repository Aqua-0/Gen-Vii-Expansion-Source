/* Syrup Bomb installs its three-turn state on the actual struck target. */
after_hit_syrup_bomb:
    cmp     r6, #FINAL_EVENT_DAMAGE_END_HIT
    bne     runtime_post_hit_parent
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     runtime_post_hit_suppress
    mov     r0, #FINAL_EVAR_TARGET1
    bl      READ_EVENT_FIELD
    str     r0, [r4, #0x1c]
    mov     r0, #3
    str     r0, [r4, #0x24]
    mov     r0, #1
    str     r0, [r4, #0x20]
    str     r0, [r4, #0x34]
    b       runtime_post_hit_suppress
