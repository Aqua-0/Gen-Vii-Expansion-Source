/*
 * The high nibble of the persistent battle flags is unused by retail.  These
 * bits are cleared when the battle copy is created and survive switching.
 * r0=flow, r1=poke, r2=mask.
 */
expanded_ability_once_per_battle_is_set:
    push    {r4, r5, r6, lr}
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    bl      LOOK_UP_BATTLER
    ldrb    r0, [r0, #REM_BPP_PERM_FLAGS]
    tst     r0, r6
    movne   r0, #1
    moveq   r0, #0
    pop     {r4, r5, r6, pc}

/* Same arguments; atomically set the bit and return one only on first use. */
expanded_ability_once_per_battle_try_set:
    push    {r4, r5, r6, lr}
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    bl      LOOK_UP_BATTLER
    ldrb    r1, [r0, #REM_BPP_PERM_FLAGS]
    tst     r1, r6
    movne   r0, #0
    popne   {r4, r5, r6, pc}
    orr     r1, r1, r6
    strb    r1, [r0, #REM_BPP_PERM_FLAGS]
    mov     r0, #1
    pop     {r4, r5, r6, pc}

/*
 * Ruin identities do not stack with another live copy of the same Ability.
 * Their owner is exempt, so the first factor owned by someone other than the
 * current attacker/defender is the one which applies.  This distinction
 * matters when two battlers carry the same Ruin Ability.
 * r0=current factor, r1=current subject; return one only for that factor.
 */
expanded_ability_is_first_applicable_ruin_factor:
    push    {r4, r5, r6, r7, lr}
    sub     sp, sp, #4
    mov     r4, r0
    mov     r7, r1
    ldrh    r5, [r4, #0x38]
1:
    adr     r0, 1b
    ldr     r1, =1b - REM_EVENT_SYSTEM_LITERAL
    sub     r0, r0, r1
    ldr     r0, [r0]
    cmp     r0, #0
    beq     4f
    ldr     r6, [r0, #4]
2:
    cmp     r6, #0
    beq     4f
    ldrb    r0, [r6, #0x10]
    cmp     r0, #REM_FACTOR_ABILITY
    bne     3f
    ldrh    r0, [r6, #0x38]
    cmp     r0, r5
    bne     3f
    ldrb    r0, [r6, #0x3a]
    cmp     r0, r7
    beq     3f
    cmp     r6, r4
    moveq   r0, #1
    movne   r0, #0
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, pc}
3:
    ldr     r6, [r6, #4]
    b       2b
4:
    mov     r0, #0
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, pc}
    .ltorg

/* r0=flow, r1=owner; return fainted teammates, capped by caller at five. */
expanded_ability_count_fainted_allies:
    push    {r4, r5, r6, r7, r8, lr}
    mov     r4, r0
    mov     r8, r1
    mov     r0, r8
    bl      effect_party_base
    mov     r5, r0
    add     r6, r5, #6
    mov     r7, #0
1:
    cmp     r5, r6
    bhs     3f
    cmp     r5, r8
    beq     2f
    mov     r0, r4
    mov     r1, r5
    bl      find_battler_including_bench
    cmp     r0, #0
    beq     2f
    bl      IS_FAINTED
    cmp     r0, #0
    addne   r7, r7, #1
2:
    add     r5, r5, #1
    b       1b
3:
    mov     r0, r7
    pop     {r4, r5, r6, r7, r8, pc}

/* Return one when the native target list records a KO by this Ability owner. */
expanded_ability_owner_scored_ko:
    push    {r4, r5, lr}
    sub     sp, sp, #4
    mov     r0, r5
    bl      CHECK_KNOCKOUT_CONTEXT
    cmp     r0, #0
    bne     2f
    mov     r0, r4
    mov     r1, r5
    mov     r2, r8
    add     r3, r4, #0x1c
    bl      COUNT_KNOCKOUTS
    cmp     r0, #0
    movne   r0, #1
    bne     3f
2:
    mov     r0, #0
3:
    add     sp, sp, #4
    pop     {r4, r5, pc}
    nop
    nop
    nop
    nop
