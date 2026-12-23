.section .text.damage_selector, "ax", %progbits
.global damage_move_selection_gate
.type damage_move_selection_gate, %function
damage_move_selection_gate:
    /*
     * move availability check entry:
     *   r0 = BTL_CLIENT*, r1 = BTL_POKEPARAM*, r2 = move,
     *   r3 = is Z-Move, [sp] = optional BTLV_STRPARAM*.
     */
    ldr     ip, =893
    cmp     r2, ip
    beq     1f
    ldr     ip, =901
    cmp     r2, ip
    bne     damage_move_selector_original
1:
    cmp     r3, #0
    bne     damage_move_selector_original
    push    {r0, r1, r2, r3, ip, lr}

    /* Match Torment's previous-Z-Move exception. */
    ldr     r0, [sp, #4]
    bl      LAST_MOVE_WAS_Z_MOVE
    cmp     r0, #0
    bne     damage_move_selector_restore_original

    ldr     r0, [sp, #4]
    bl      READ_PREVIOUS_BASE_MOVE
    ldr     ip, [sp, #8]
    cmp     r0, ip
    pop     {r0, r1, r2, r3, ip, lr}
    bne     damage_move_selector_original

    /* Public and AI checks pass no string parameter. */
    ldr     ip, [sp]
    cmp     ip, #0
    beq     damage_move_selector_reject
    push    {r4, r5, r6, lr}
    mov     r4, ip
    mov     r5, r1
    mov     r6, r2

    mov     r0, r4
    mov     r1, #BTL_STRTYPE_SET
    mov     r2, #0x400
    add     r2, r2, #0xc4
    bl      SET_BATTLE_MESSAGE

    mov     r0, r4
    ldrb    r1, [r5, #BTL_POKEPARAM_ID_OFFSET]
    bl      APPEND_BATTLE_MESSAGE_ARG
    mov     r0, r4
    mov     r1, r6
    bl      APPEND_BATTLE_MESSAGE_ARG
    pop     {r4, r5, r6, lr}

damage_move_selector_reject:
    mov     r0, #1
    bx      lr

damage_move_selector_restore_original:
    pop     {r0, r1, r2, r3, ip, lr}

damage_move_selector_original:
    .word   0xe92d47f0             /* displaced push {r4-r10, lr} */
    b       MOVE_SELECTOR_CONTINUE
    .ltorg
.size damage_move_selection_gate, . - damage_move_selection_gate
