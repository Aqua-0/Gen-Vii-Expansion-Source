/* Match the move ID and attacker before saving the first target at +0x1c and
 * the three-turn counter at +0x24.
 */
turn_after_hit_syrup_bomb:
    cmp     r6, #FINAL_EVENT_DAMAGE_END_HIT
    bne     runtime_post_hit_parent
    mov r0,#18
    bl READ_EVENT_FIELD
    cmp r0,r7
    bne runtime_post_hit_suppress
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



.ltorg
