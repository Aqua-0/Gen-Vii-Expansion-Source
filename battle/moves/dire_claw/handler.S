/* Roll the 50 percent activation chance first. On success a second draw
 * selects paralysis, sleep or poison.
 */
effect_dire_claw:
    cmp     r6, #FINAL_EVENT_DAMAGE_END_HIT
    bne     finish_move_event
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, #100
    bl      ROLL_BELOW
    cmp     r0, #50
    bhs     finish_move_event
    mov     r0, #3
    bl      ROLL_BELOW
    cmp     r0, #0
    moveq   r11, #FINAL_SICK_PARALYSIS
    cmp     r0, #1
    moveq   r11, #FINAL_SICK_SLEEP
    cmp     r0, #2
    moveq   r11, #FINAL_SICK_POISON
    mov     r0, #FINAL_EVAR_DEF
    bl      READ_EVENT_FIELD
    mov     r2, r0
    mov     r0, r5
    mov     r1, r8
    mov     r3, r11
    bl      queue_persistent_status
    b       finish_move_event
effect_mid_pool_1:
    .ltorg
