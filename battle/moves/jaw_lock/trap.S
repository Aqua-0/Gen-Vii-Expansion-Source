/* Check the attacker and hit target before applying the two trap effects. Both
 * belong to the same hit.
 */
.balign 4

turn_jaw_trap:
    push    {r4, r5, r6, r7, lr}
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
    mov r7,r1
    add r0,r7,#24
    ldr r1,=MSG_JAW
    mov r2,r6
    mov r3,#0
    mov ip,#0
    bl unified_init_message
    mov r1,r7
    mov r0,r4
    bl COMMIT_BATTLE_EFFECT
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, pc}



turn_after_hit_jaw_lock:
    cmp     r6, #FINAL_EVENT_DAMAGE_END_HIT
    bne     runtime_post_hit_suppress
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
    mov     r9, r0
    mov     r0, #1
    str     r0, [r4, #0x20]
    str     r0, [r4, #0x34]
    mov     r0, r5
    mov     r1, r8
    mov     r2, r9
    mov     r3, r8
    bl      effect_push_trap
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    mov     r3, r9
    bl      turn_jaw_trap
    b       runtime_post_hit_suppress



.ltorg
