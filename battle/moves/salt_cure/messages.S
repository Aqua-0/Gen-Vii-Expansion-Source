/* Attach the residual effect to the target before queuing the message for that
 * battler.
 */
unified_effect_add_salt_cure_state:
    push    {r4, r5, r6, r7, r8, lr}
    mov     r4, r0
    mov     r5, r1
    mov     r6, r5
1:
    ldr     r0, [r6, #0]
    cmp     r0, #0
    movne   r6, r0
    bne     1b
2:
    ldrb    r0, [r6, #0x10]
    cmp     r0, #FINAL_FACTOR_MOVE
    bne     3f
    ldrh    r0, [r6, #0x38]
    ldr     r1, =FINAL_FACTOR_SALT_CURE_STATE
    cmp     r0, r1
    bne     3f
    ldrb    r0, [r6, #0x3a]
    cmp     r0, r4
    beq     5f
3:
    ldr     r6, [r6, #4]
    cmp     r6, #0
    bne     2b

    sub     sp, sp, #16
    str     r4, [sp, #0]
    ldr     r0, [r5, #8]
    str     r0, [sp, #4]
    ldr     r0, [r5, #0x18]
    mov     r0, r0, lsr #16
    and     r0, r0, #0xff
    str     r0, [sp, #8]
    mov     r0, #0
    str     r0, [sp, #12]
    ldr     r3, [r5, #0x14]
    bic     r3, r3, #0xff000000
    mov     r2, #0              
    ldr     r1, =FINAL_FACTOR_SALT_CURE_STATE
    mov     r0, #FINAL_FACTOR_MOVE
    bl      REGISTER_BATTLE_FACTOR
    add     sp, sp, #16
    ldr r0,[sp,#4]
    ldr r1,=MSG_salt
    mov r2,r4
    mov r3,#0
    mov ip,#0
    bl unified_queue_message
5:
    pop     {r4, r5, r6, r7, r8, pc}



.ltorg
