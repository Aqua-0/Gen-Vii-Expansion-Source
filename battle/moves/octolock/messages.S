/* The initial trap gets a message. Later turn-end events reuse the stored
 * target after validating it.
 */
unified_trap_octolock:
    push    {r4, r5, r6, r7, r8, r9, lr}
    sub     sp, sp, #4
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    mov     r0, r4
    mov     r1, #FINAL_HANDEX_ADD_SICK
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r1, r0
    mov     r0, #FINAL_SICK_TRAP
    strh    r0, [r1, #4]
    mov     r0, r5, lsl #3
    orr     r0, r0, r7, lsl #8
    orr     r0, r0, #3
    str     r0, [r1, #8]
    mov     r0, #0
    str     r0, [r1, #12]
    strb    r0, [r1, #16]
    mov     r0, #1
    strb    r0, [r1, #17]
    mov     r0, #0
    strb    r0, [r1, #18]
    strb    r0, [r1, #19]
    strb    r6, [r1, #20]
    strb    r0, [r1, #21]
    mov r8,r1
    add r0,r8,#24
    ldr r1,=MSG_octolock
    mov r2,r6
    mov r3,#0
    mov ip,#0
    bl unified_init_message
    mov r1,r8
    mov r0,r4
    bl COMMIT_BATTLE_EFFECT
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, r8, r9, pc}



.ltorg

unified_effect_octolock:
    cmp     r6, #FINAL_EVENT_UNCATEGORIZE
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
    mov     r0, #FINAL_EVAR_TARGET1
    bl      READ_EVENT_FIELD
    str     r0, [r4, #0x1c]
    mov     r9, r0
    mov     r0, #1
    str     r0, [r4, #0x20]
    str     r0, [r4, #0x34]
    mov     r0, r5
    mov     r1, r8
    mov     r2, r9
    mov     r3, r8
    bl      unified_trap_octolock
    b       finish_move_event
2:
    ldr     r0, [r4, #0x20]
    cmp     r0, #0
    beq     finish_move_event
    bl      effect_validate_stored_target
    ldr     r0, [r4, #0x20]
    cmp     r0, #0
    beq     finish_move_event
    ldr     r10, [r4, #0x1c]
    mov     r0, r5
    mov     r1, r8
    mov     r2, r10
    mov     r3, #2
    mvn     r9, #0
    str     r9, [sp]
    bl      queue_stat_change_with_stack_amount
    mov     r0, r5
    mov     r1, r8
    mov     r2, r10
    mov     r3, #4
    mvn     r9, #0
    str     r9, [sp]
    bl      queue_stat_change_with_stack_amount
    b       finish_move_event


.ltorg
