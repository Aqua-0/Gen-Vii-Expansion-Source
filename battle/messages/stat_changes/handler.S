unified_effect_push_crit_rank:
    push    {r4, r5, r6, r7, r8, r9, r10, r11, lr}
    sub     sp, sp, #4
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    mov     r0, r4
    mov     r1, r6
    bl      LOOK_UP_BATTLER
    mov     r8, r0
    ldrb    r9, [r8, #FINAL_BPP_CRIT_RANK]
    add     r9, r9, r7
    cmp     r9, #4
    movhi   r9, #4
    mov     r0, r4
    mov     r1, #FINAL_HANDEX_SET_RANK
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r10, r0
    strb    r6, [r10, #4]
    mov     r11, #1
1:
    mov     r0, r8
    mov     r1, r11
    bl      READ_BATTLER_FIELD
    add     r1, r10, r11
    add     r1, r1, #4
    strb    r0, [r1]
    add     r11, r11, #1
    cmp     r11, #8
    blo     1b
    strb    r9, [r10, #12]
    mov     r0, r4
    mov     r1, r10
    bl      COMMIT_BATTLE_EFFECT
    mov r0,r4
    ldr r1,=MSG_cheer
    mov r2,r6
    mov r3,#0
    mov ip,#0
    bl unified_queue_success

    add     sp, sp, #4
    pop     {r4, r5, r6, r7, r8, r9, r10, r11, pc}



.ltorg

unified_expanded_ability_push_copy_ranks:
    push    {r4, r5, r6, r7, r8, r9, r10, lr}
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    mov     r0, r4
    mov     r1, #REM_HANDEX_SET_RANK
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r8, r0
    strb    r6, [r8, #4]
    mov     r9, #1
1:
    mov     r0, r7
    mov     r1, r9
    bl      READ_BATTLER_FIELD
    add     r1, r8, r9
    add     r1, r1, #4
    strb    r0, [r1]
    add     r9, r9, #1
    cmp     r9, #8
    blo     1b
    mov     r0, r4
    mov     r1, r6
    bl      LOOK_UP_BATTLER
    ldrb    r0, [r0, #FINAL_BPP_CRIT_RANK]
    strb    r0, [r8, #12]
    mov     r0, r4
    mov     r1, r8
    bl      COMMIT_BATTLE_EFFECT
    mov r0,r4
    ldr r1,=MSG_costar
    mov r2,r6
    mov r3,#0
    mov ip,#0
    bl unified_queue_success

    pop     {r4, r5, r6, r7, r8, r9, r10, pc}



.ltorg
