effect_syrup_bomb:
    cmp     r6, #FINAL_EVENT_DAMAGE_END_HIT
    beq     1f
    cmp     r6, #FINAL_EVENT_TURN_END
    beq     2f
    cmp     r6, #FINAL_EVENT_ACTPROC_START
    bne     finish_move_event
    bl      effect_validate_stored_target
    b       finish_move_event
1:
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, #FINAL_EVAR_DEF
    bl      READ_EVENT_FIELD
    str     r0, [r4, #0x1c]
    mov     r0, #3
    str     r0, [r4, #0x24]        /* remaining turn-end drops */
    mov     r0, #1
    str     r0, [r4, #0x20]
    str     r0, [r4, #0x34]
    b       finish_move_event
2:
    ldr     r0, [r4, #0x20]
    cmp     r0, #0
    beq     finish_move_event
    bl      effect_validate_stored_target
    ldr     r0, [r4, #0x20]
    cmp     r0, #0
    beq     finish_move_event
    ldr     r9, [r4, #0x24]
    cmp     r9, #0
    beq     3f
    ldr     r10, [r4, #0x1c]
    mov     r0, r5
    mov     r1, r8
    mov     r2, r10
    mov     r3, #5
    mvn     r11, #0
    str     r11, [sp]
    bl      queue_stat_change_with_stack_amount
    subs    r9, r9, #1
    str     r9, [r4, #0x24]
    bne     finish_move_event
3:
    mov     r0, #0
    str     r0, [r4, #0x20]
    str     r0, [r4, #0x34]
    b       finish_move_event
