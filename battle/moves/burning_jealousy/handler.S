/* ------------------------------------------------------------------------- */
/* Item and post-hit secondary mechanics.                                    */

effect_burning_jealousy:
    cmp     r6, #FINAL_EVENT_DAMAGE_END_HIT
    bne     finish_move_event
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, #FINAL_EVAR_TARGET_COUNT
    bl      READ_EVENT_FIELD
    mov     r9, r0
    mov     r10, #0
1:
    cmp     r10, r9
    bhs     finish_move_event
    add     r0, r10, #FINAL_EVAR_TARGET1
    bl      READ_EVENT_FIELD
    mov     r11, r0
    mov     r0, r5
    mov     r1, r11
    bl      LOOK_UP_BATTLER
    bl      effect_any_rank_above
    cmp     r0, #0
    beq     2f
    mov     r0, r5
    mov     r1, r8
    mov     r2, r11
    mov     r3, #FINAL_SICK_BURN
    bl      queue_persistent_status
2:
    add     r10, r10, #1
    b       1b
