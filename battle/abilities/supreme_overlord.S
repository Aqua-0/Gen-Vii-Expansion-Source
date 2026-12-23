/* Clamp the fainted ally count to five before indexing the six fixed-point
 * multipliers from 1.0 to 1.5.
 */
expanded_ability_supreme_overlord:
    cmp     r6, #REM_EVENT_ATTACKER_POWER
    bne     finish_ability_event
    bl      attacker_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    bl      expanded_ability_count_fainted_allies
    cmp     r0, #5
    movhi   r0, #5
    adr     r1, expanded_ability_supreme_ratios
    ldr     r1, [r1, r0, lsl #2]
    mov     r0, #REM_EVAR_RATIO
    bl      SCALE_EVENT_FIELD
    b       finish_ability_event

.align 2
expanded_ability_supreme_ratios:
    .word   0x1000, 0x119a, 0x1333, 0x14cd, 0x1666, 0x1800
