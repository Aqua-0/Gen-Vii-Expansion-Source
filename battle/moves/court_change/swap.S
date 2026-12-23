/* Resolve the user's side from its trainer before building the removal and
 * addition commands.
 */
court_resolution_swap:
    push    {r4, r5, r6, r7, r8, r9, r10, r11, lr}
    sub     sp, sp, #36
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    
    mov     r0, r5
    bl      FIND_BATTLER_TRAINER
    and     r7, r0, #1
    eor     r8, r7, #1
    mov     r0, #0
    str     r0, [sp, #0]           
    str     r0, [sp, #4]           
    str     r0, [sp, #8]
    str     r0, [sp, #12]
    str     r0, [sp, #16]
    str     r0, [sp, #20]
    str     r0, [sp, #24]
    str     r0, [sp, #28]
    str r0,[sp,#32]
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
    ldr r0,[r10,#20]
    cmp r0,#0
    beq 1f
    mov     r0, #1
    str     r0, [sp, #0]
    ldr     r0, [r10, #8]
    bl court_expanded_ability_cont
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
    ldr r0,[r10,#20]
    cmp r0,#0
    beq 2f
    mov     r0, #1
    str     r0, [sp, #4]
    ldr     r0, [r10, #8]
    bl court_expanded_ability_cont
    str     r0, [sp, #20]
    ldr     r0, [r10, #12]
    str     r0, [sp, #24]
    ldr     r0, [r10, #20]
    cmp     r0, #0
    moveq   r0, #1
    str     r0, [sp, #28]
2:
    ldr r0,[sp]
    ldr r1,[sp,#4]
    orr r0,r0,r1
    str r0,[sp,#32]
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
    mov     r1, #31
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
    mov     r1, #31
    mov     r2, r7
    mov     r3, r6
    bl      effect_push_side_add
    subs    r11, r11, #1
    b       7b
9:
    ldr r0,[sp,#32]
    add     sp, sp, #36
    pop     {r4, r5, r6, r7, r8, r9, r10, r11, pc}

    .ltorg




court_resolution_remove:
    push    {r4, r5, r6, r7, r8, lr}
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    mov     r0, r4
    mov     r1, #FINAL_HANDEX_SIDE_REMOVE
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r8, r0
    mov     r0, #0
    strb    r0, [r8, #4]
    strb    r0, [r8, #5]
    strb    r0, [r8, #6]
    strb    r0, [r8, #7]
    mov     r0, r7, lsr #3
    and     r1, r7, #7
    mov     r2, #1
    lsl     r2, r2, r1
    add     r0, r8, r0
    strb    r2, [r0, #5]
    mov r0,#4
    strb r0,[r8,#4]
    strb    r6, [r8, #8]
    mov     r0, r4
    mov     r1, r8
    bl      COMMIT_BATTLE_EFFECT
    pop     {r4, r5, r6, r7, r8, pc}



court_expanded_ability_cont:
    and r1,r0,#7
    cmp r1,#2
    bxne lr
    mov r1,r0,lsr #8
    and r1,r1,#63
    ldr r2,[r10,#16]
    subs r1,r1,r2
    movls r1,#1
    bic r0,r0,#0x3f00
    orr r0,r0,r1,lsl #8
    bx lr
