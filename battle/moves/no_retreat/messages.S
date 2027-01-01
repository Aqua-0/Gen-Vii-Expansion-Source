/* Keep the message on the execution path so a rejected repeat cannot announce
 * another boost.
 */
unified_trap_retreat:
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
    ldr r1,=MSG_retreat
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

unified_effect_no_retreat:
    cmp     r6, #FINAL_EVENT_EXEC_CHECK3
    beq     1f
    cmp     r6, #FINAL_EVENT_UNCATEGORIZE
    bne     finish_move_event
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r9, #1
2:
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    mov     r3, r9
    bl      queue_stat_change
    add     r9, r9, #1
    cmp     r9, #6
    blo     2b
    bl      no_retreat_try_self_trap
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    mov     r3, r8
    bl      unified_trap_retreat
    b       finish_move_event
1:
    bl      event_battler_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, #FINAL_EVAR_WAZAID
    bl      READ_EVENT_FIELD
    ldr     ip, =748
    cmp     r0, ip
    bne     finish_move_event
    ldr     r0, [r4, #0x1c]
    cmp     r0, #0
    beq     finish_move_event
    bl      effect_set_fail
    b       finish_move_event


.ltorg
