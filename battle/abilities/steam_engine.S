.section .text.steam_engine, "ax", %progbits
.global donor_water_compaction_steam_engine
.type donor_water_compaction_steam_engine, %function
donor_water_compaction_steam_engine:
    push    {r4, r5, r6, r7, r8, lr}
    ldrh    r6, [r0, #0x38]
    mov     r5, r1
    mov     r4, r2

    /* The Ability owner must be the current defender. */
    mov     r0, #4
    bl      READ_EVENT_FIELD
    cmp     r0, r4
    bne     9f

    /* Preserve stock substitute/no-reaction handling. */
    mov     r0, #75
    bl      READ_EVENT_FIELD
    cmp     r0, #0
    bne     9f

    mov     r0, #25
    bl      READ_EVENT_FIELD

    /* Water Compaction (195): Water hit, Defense +2. */
    cmp     r6, #195
    cmpeq   r0, #10
    moveq   r7, #2
    moveq   r8, #2
    beq     1f

    /* Steam Engine (243): Fire or Water hit, Speed +6. */
    cmp     r6, #243
    bne     9f
    cmp     r0, #9
    cmpne   r0, #10
    bne     9f
    mov     r7, #5
    mov     r8, #6

1:
    mov     r2, r4
    mov     r1, #13
    mov     r0, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r1, r0
    ldr     r3, [r1]
    mov     r0, #1
    strb    r4, [r1, #12]
    strb    r0, [r1, #16]
    orr     r3, r3, #0x800000
    str     r3, [r1]
    strb    r7, [r1, #4]
    strb    r8, [r1, #17]
    mov     r0, r5
    pop     {r4, r5, r6, r7, r8, lr}
    b       COMMIT_BATTLE_EFFECT
9:
    pop     {r4, r5, r6, r7, r8, pc}
.size donor_water_compaction_steam_engine, . - donor_water_compaction_steam_engine
