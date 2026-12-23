/* Check the attacker's side and move type 8. Unlike Power Spot, this path
 * permits the holder's own attack.
 */
entry_ability_steely_spirit:
    push    {r4, r5, r6, lr}
    mov     r4, r1
    mov     r5, r2
    mov     r0, #EVAR_POKEID_ATK
    bl      READ_EVENT_FIELD
    mov     r6, r0
    ldr     r0, [r4, #4]
    mov     r1, r5
    mov     r2, r6
    bl      ARE_ALLIES
    cmp     r0, #0
    beq     9f
    mov     r0, #EVAR_WAZA_TYPE
    bl      READ_EVENT_FIELD
    cmp     r0, #8
    bne     9f
    mov     r0, #EVAR_RATIO
    mov     r1, #0x1800
    bl      SCALE_EVENT_FIELD
9:
    pop     {r4, r5, r6, pc}
    .ltorg
.size entry_ability_power_handler, . - entry_ability_power_handler
