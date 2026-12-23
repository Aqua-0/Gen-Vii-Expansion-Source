/* Fur Coat (169) and Ice Scales (246) share one defense multiplier. Apply it
 * only to the holder and select physical or special damage by ability.
 */
.section .text.ice_scales, "ax", %progbits
.global donor_fur_coat_ice_scales
.type donor_fur_coat_ice_scales, %function
donor_fur_coat_ice_scales:
    push    {r4, r5, r6, lr}
    ldrh    r5, [r0, #0x38]
    mov     r4, r2

    mov     r0, #4
    bl      READ_EVENT_FIELD
    cmp     r0, r4
    bne     9f

    mov     r0, #30
    bl      READ_EVENT_FIELD

    cmp     r5, #169
    cmpeq   r0, #1
    beq     8f

    cmp     r5, #246
    cmpeq   r0, #2
    bne     9f

8:
    pop     {r4, r5, r6, lr}
    mov     r1, #0x2000
    mov     r0, #57
    b       SCALE_EVENT_FIELD
9:
    pop     {r4, r5, r6, pc}
.size donor_fur_coat_ice_scales, . - donor_fur_coat_ice_scales
