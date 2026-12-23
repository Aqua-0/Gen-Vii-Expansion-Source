/* Reuse the type immunity and healing paths so a Ground hit can be blocked
 * even when no HP can be restored.
 */
.section .text.earth_eater, "ax", %progbits
.global donor_water_absorb_earth_eater
.type donor_water_absorb_earth_eater, %function
donor_water_absorb_earth_eater:
    push    {r4, r5, r6, lr}
    ldrh    r6, [r0, #0x38]
    mov     r4, r1
    mov     r5, r2

    cmp     r6, #11
    moveq   r2, #10
    beq     1f
    sub     r6, r6, #0x100
    cmp     r6, #41
    moveq   r2, #4
    bne     9f

1:
    mov     r1, r5
    mov     r0, r4
    bl      COMMON_TYPE_NO_EFFECT
    cmp     r0, #0
    beq     9f

    mov     r1, r5
    mov     r0, r4
    pop     {r4, r5, r6, lr}
    mov     r2, #4
    b       COMMON_TYPE_RECOVER_HP
9:
    pop     {r4, r5, r6, pc}
.size donor_water_absorb_earth_eater, . - donor_water_absorb_earth_eater
