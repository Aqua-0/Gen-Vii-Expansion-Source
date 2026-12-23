effect_protect_moves:
    cmp     r6, #FINAL_EVENT_PROTECT_SUCCESS
    bne     allow_move_event
    mov     r0, #FINAL_EVAR_DEF
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_move_event
    mov     r0, #FINAL_EVAR_CONTACT
    bl      READ_EVENT_FIELD
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, #FINAL_EVAR_ATK
    bl      READ_EVENT_FIELD
    mov     r10, r0
    ldr     ip, =792
    cmp     r7, ip
    beq     1f
    ldr     ip, =852
    cmp     r7, ip
    beq     2f
    /* Burning Bulwark burns a contact attacker. */
    mov     r0, r5
    mov     r1, r8
    mov     r2, r10
    mov     r3, #FINAL_SICK_BURN
    bl      queue_persistent_status
    b       finish_move_event
1:
    mov     r0, r5
    mov     r1, r8
    mov     r2, r10
    mov     r3, #2
    mvn     r9, #1                 /* -2 */
    str     r9, [sp]
    bl      queue_stat_change_with_stack_amount
    b       finish_move_event
2:
    mov     r0, r5
    mov     r1, r8
    mov     r2, r10
    mov     r3, #5
    mvn     r9, #0                 /* -1 */
    str     r9, [sp]
    bl      queue_stat_change_with_stack_amount
    b       finish_move_event
