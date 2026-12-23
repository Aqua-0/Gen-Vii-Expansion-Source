/* Swap one side-effect slot between the two active sides. */
effect_court_swap_effect:
    push    {r4, r5, r6, r7, r8, r9, r10, r11, lr}
    sub     sp, sp, #36
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    /*
     * Poke IDs are six-member client blocks (0-5, 6-11, 12-17, 18-23).
     * Battle sides are the low bit of the owning client, not the high half of
     * the raw Poke-ID range.
     */
    mov     r0, r5
    bl      FIND_BATTLER_TRAINER
    and     r7, r0, #1
    eor     r8, r7, #1
    mov     r0, #0
    str     r0, [sp, #0]           /* active side */
    str     r0, [sp, #4]           /* active other */
    str     r0, [sp, #8]
    str     r0, [sp, #12]
    str     r0, [sp, #16]
    str     r0, [sp, #20]
    str     r0, [sp, #24]
    str     r0, [sp, #28]
    ldr     r9, [r4, #8]
    ldr     r9, [r9, #FINAL_SIDE_MANAGER_PTR]
    cmp     r9, #0
    beq     9f
    mov     r0, #FINAL_SIDE_EFFECT_COUNT
    mla     r0, r7, r0, r6
    add     r0, r9, r0, lsl #2
    ldr     r10, [r0, #4]
    cmp     r10, #0
    beq     1f
    mov     r0, #1
    str     r0, [sp, #0]
    ldr     r0, [r10, #8]
    str     r0, [sp, #8]
    ldr     r0, [r10, #12]
    str     r0, [sp, #12]
    ldr     r0, [r10, #20]
    cmp     r0, #0
    moveq   r0, #1
    str     r0, [sp, #16]
1:
    mov     r0, #FINAL_SIDE_EFFECT_COUNT
    mla     r0, r8, r0, r6
    add     r0, r9, r0, lsl #2
    ldr     r10, [r0, #4]
    cmp     r10, #0
    beq     2f
    mov     r0, #1
    str     r0, [sp, #4]
    ldr     r0, [r10, #8]
    str     r0, [sp, #20]
    ldr     r0, [r10, #12]
    str     r0, [sp, #24]
    ldr     r0, [r10, #20]
    cmp     r0, #0
    moveq   r0, #1
    str     r0, [sp, #28]
2:
    ldr     r0, [sp, #0]
    cmp     r0, #0
    beq     3f
    mov     r0, r4
    mov     r1, r5
    mov     r2, r7
    mov     r3, r6
    bl      effect_push_side_remove_one
3:
    ldr     r0, [sp, #4]
    cmp     r0, #0
    beq     4f
    mov     r0, r4
    mov     r1, r5
    mov     r2, r8
    mov     r3, r6
    bl      effect_push_side_remove_one
4:
    ldr     r11, [sp, #16]
5:
    cmp     r11, #0
    beq     6f
    ldr     r0, [sp, #8]
    str     r0, [sp, #0]
    ldr     r0, [sp, #12]
    str     r0, [sp, #4]
    mov     r0, r4
    mov     r1, r5
    mov     r2, r8
    mov     r3, r6
    bl      effect_push_side_add
    subs    r11, r11, #1
    b       5b
6:
    ldr     r11, [sp, #28]
7:
    cmp     r11, #0
    beq     9f
    ldr     r0, [sp, #20]
    str     r0, [sp, #0]
    ldr     r0, [sp, #24]
    str     r0, [sp, #4]
    mov     r0, r4
    mov     r1, r5
    mov     r2, r7
    mov     r3, r6
    bl      effect_push_side_add
    subs    r11, r11, #1
    b       7b
9:
    add     sp, sp, #36
    pop     {r4, r5, r6, r7, r8, r9, r10, r11, pc}

    .ltorg
.size effect_event_dispatch, . - effect_event_dispatch
