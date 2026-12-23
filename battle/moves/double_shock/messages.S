/* Keep the failure check separate from the hit notification so a miss cannot
 * announce a type change.
 */
unified_shock_type:
    push    {r4, r5, r6, r7, lr}
    sub     sp, sp, #4
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    mov     r0, r4
    mov     r1, #FINAL_HANDEX_CHANGE_TYPE
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r1, r0
    strh    r7, [r1, #4]
    mov     r0, #0
    strb    r0, [r1, #6]
    strb    r6, [r1, #7]
    strb    r0, [r1, #8]
    strb    r0, [r1, #9]
    mov r0,#1
    strb r0,[r1,#8]
    mov r0,r4
    bl COMMIT_BATTLE_EFFECT
    mov r0,r4
    ldr r1,=MSG_shock
    mov r2,r6
    mov r3,#0
    mov ip,#0
    bl unified_queue_success

    add     sp, sp, #4
    pop     {r4, r5, r6, r7, pc}



.ltorg

unified_effect_double_shock:
    cmp     r6, #FINAL_EVENT_EXEC_CHECK3
    beq     1f
    cmp     r6, #FINAL_EVENT_DAMAGE_END_HIT_L1
    bne     finish_move_event
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, r5
    mov     r1, r8
    bl      LOOK_UP_BATTLER
    bl      READ_BATTLER_TYPE
    mov     r10, r0
    and     r1, r10, #0x1f
    mov     r2, r10, lsr #5
    and     r2, r2, #0x1f
    cmp     r1, #FINAL_TYPE_ELECTRIC
    bne     2f
    cmp     r2, #FINAL_TYPE_ELECTRIC
    beq     3f
    mov     r1, r2
    b       4f
2:
    cmp     r2, #FINAL_TYPE_ELECTRIC
    bne     finish_move_event
4:
    orr     r10, r1, r1, lsl #5
    orr     r10, r10, #(FINAL_TYPE_NULL << 10)
    b       5f
3:
    ldr     r10, =0x4a52
5:
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    mov     r3, r10
    bl      unified_shock_type
    b       finish_move_event
1:
    bl      event_battler_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, r5
    mov     r1, r8
    bl      LOOK_UP_BATTLER
    bl      READ_BATTLER_TYPE
    and     r1, r0, #0x1f
    mov     r2, r0, lsr #5
    and     r2, r2, #0x1f
    cmp     r1, #FINAL_TYPE_ELECTRIC
    cmpne   r2, #FINAL_TYPE_ELECTRIC
    beq     finish_move_event
    bl      effect_set_fail
    b       finish_move_event


.ltorg
