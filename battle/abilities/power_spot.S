/* Exclude the holder first. The side check alone would also allow the holder
 * to boost its own move.
 */
entry_ability_power_spot:
    push    {r4, r5, r6, lr}
    mov     r4, r1
    mov     r5, r2
    mov     r0, #EVAR_POKEID_ATK
    bl      READ_EVENT_FIELD
    mov     r6, r0
    cmp     r6, r5
    beq     9f
    ldr     r0, [r4, #4]
    mov     r1, r5
    mov     r2, r6
    bl      ARE_ALLIES
    cmp     r0, #0
    beq     9f
    mov     r0, #EVAR_RATIO
    ldr     r1, =0x14cd
    bl      SCALE_EVENT_FIELD
9:
    pop     {r4, r5, r6, pc}
