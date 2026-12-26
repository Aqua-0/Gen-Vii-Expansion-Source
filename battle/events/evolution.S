.syntax unified
.arm

.section .evo_setup, "ax"
    bl      evolution_setup
.section .evo_copy, "ax"
    bl      evolution_copy
.section .evo_critical, "ax"
    bl      evolution_critical
.section .evo_hp, "ax"
    bl      evolution_damage
.section .evo_faint, "ax"
    bl      evolution_faint
.section .evo_zero, "ax"
    bl      evolution_faint

.section .text.battle_evolution, "ax"
/* Byte 30 is padding between the original form flags and status data.
 * Keep the count on the battler across switches, never in the save. */
evolution_setup:
    strb    r9, [r4, #467]
    strb    r9, [r4, #30]
    push    {r0-r3, r12, lr}
    mov     r0, r4
    bl      is_galar_farfetchd
    bne     evolution_return
    ldr     r0, [r4]
    mvn     r1, #0
    bl      evolution_write
evolution_return:
    pop     {r0-r3, r12, pc}

evolution_copy:
    strb    r0, [r4, #467]
    ldrb    r1, [r5, #30]
    strb    r1, [r4, #30]
    bx      lr

/* This path runs once per target with a nonzero critical flag,
 * including friendship criticals. r0 still selects the message. */
evolution_critical:
    push    {r0-r3, r12, lr}
    mov     r0, r9
    bl      is_galar_farfetchd
    bne     critical_done
    ldrb    r1, [r9, #30]
    cmp     r1, #3
    bhs     critical_done
    add     r1, r1, #1
    strb    r1, [r9, #30]
    cmp     r1, #3
    ldreq   r0, [r9]
    bleq    evolution_write
critical_done:
    pop     {r0-r3, r12, lr}
    ldr     r1, [sp, #56]
    bx      lr

is_galar_farfetchd:
    ldrh    r1, [r0, #12]
    cmp     r1, #83
    ldrbeq  r1, [r0, #28]
    andeq   r1, r1, #31
    cmpeq   r1, #1
    bx      lr

/* The server passes cause 4 for move recoil. Apply the original HP
 * loss first so a knockout clears the total instead of adding to it. */
evolution_damage:
    push    {r4, lr}
    bl      battle_take_hp
    cmp     r7, #4
    bne     damage_done
    ldrh    r0, [r9, #16]
    cmp     r0, #0
    beq     damage_done
    mov     r0, r9
    uxth    r1, r5
    bl      basculin_progress
damage_done:
    pop     {r4, pc}

/* The regular damage and direct knockout paths both hold the battler
 * in r4 once HP reaches zero. Restore the party pointer for the caller. */
evolution_faint:
    push    {r4, lr}
    mov     r0, r4
    mvn     r1, #0
    bl      basculin_progress
    ldr     r0, [r4]
    pop     {r4, pc}

basculin_progress:
    ldrh    r2, [r0, #12]
    ldr     r3, =550
    cmp     r2, r3
    ldrbeq  r2, [r0, #28]
    andeq   r2, r2, #31
    cmpeq   r2, #2
    bxne    lr
    ldr     r0, [r0]
evolution_write:
    ldr     r12, =party_progress
    bx      r12
    .ltorg
