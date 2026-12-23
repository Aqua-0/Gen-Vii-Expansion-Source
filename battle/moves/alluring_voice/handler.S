/* After a hit, check the defender for a positive stage before queuing
 * confusion.
 */
effect_alluring_voice:
    cmp     r6, #FINAL_EVENT_DAMAGE_END_HIT
    bne     finish_move_event
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, #FINAL_EVAR_DEF
    bl      READ_EVENT_FIELD
    mov     r11, r0
    mov     r0, r5
    mov     r1, r11
    bl      LOOK_UP_BATTLER
    bl      effect_any_rank_above
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, r5
    mov     r1, r8
    mov     r2, r11
    mov     r3, #FINAL_SICK_CONFUSION
    bl      queue_persistent_status
    b       finish_move_event
