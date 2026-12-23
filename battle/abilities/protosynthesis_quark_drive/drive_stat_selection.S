/* r0=flow, r1=Ability ID; return whether its field condition is active. */
expanded_ability_drive_field_active:
    push    {r4, lr}
    mov     r4, r1
    ldr     ip, =281
    cmp     r4, ip
    bne     1f
    bl      READ_WEATHER
    bl      IS_SUNLIGHT
    cmp     r0, #0
    movne   r0, #1
    pop     {r4, pc}
1:
    bl      READ_TERRAIN
    cmp     r0, #REM_GROUND_ELECTRIC
    moveq   r0, #1
    movne   r0, #0
    pop     {r4, pc}
    .ltorg

/*
 * Frozen legacy helper retained to preserve every later cumulative address.
 * The appended Drive lifecycle no longer calls this lazy-selection path.
 */
expanded_ability_drive_selected_stat:
    push    {r4, r5, r6, r7, lr}
    sub     sp, sp, #4
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    ldr     r0, [r7, #0x20]
    cmp     r0, #0
    ldrne   r0, [r7, #0x1c]
    bne     3f
    bl      expanded_ability_drive_field_active
    cmp     r0, #0
    bne     1f
    mov     r0, #0
    str     r0, [r7, #0x1c]
    b       3f
1:
    ldr     r0, [r7, #0x1c]
    cmp     r0, #0
    bne     3f
    mov     r0, r4
    mov     r1, r6
    bl      expanded_ability_highest_stat
    str     r0, [r7, #0x1c]
3:
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, pc}

/* r0=flow, r1=poke; return rank ID 1..5 of the highest rank-adjusted stat. */
expanded_ability_highest_stat:
    push    {r4, r5, r6, r7, r8, lr}
    mov     r4, r0
    mov     r5, r1
    bl      LOOK_UP_BATTLER
    mov     r6, r0
    mov     r7, #1
    mov     r8, #0
    mov     r5, #1
1:
    mov     r0, r6
    add     r1, r5, #7
    bl      READ_BATTLER_FIELD
    cmp     r0, r8
    movhi   r8, r0
    movhi   r7, r5
    add     r5, r5, #1
    cmp     r5, #6
    blo     1b
    mov     r0, r7
    pop     {r4, r5, r6, r7, r8, pc}
