.section .text.well_baked, "ax", %progbits
.global donor_sap_sipper_well_baked_body
.type donor_sap_sipper_well_baked_body, %function
donor_sap_sipper_well_baked_body:
    push    {r4, r5, r6, r7, r8, lr}
    ldrh    r8, [r0, #0x38]
    mov     r4, r1
    mov     r5, r2

    /* Sap Sipper (157): Grass immunity, Attack +1. */
    cmp     r8, #157
    moveq   r2, #11
    moveq   r6, #1
    moveq   r7, #1
    beq     1f

    /* Well-Baked Body (273): Fire immunity, Defense +2. */
    sub     r8, r8, #0x100
    cmp     r8, #17
    moveq   r2, #9
    moveq   r6, #2
    moveq   r7, #2
    bne     9f

1:
    mov     r1, r5
    mov     r0, r4
    bl      COMMON_TYPE_NO_EFFECT
    cmp     r0, #0
    beq     9f

    mov     r3, r7
    mov     r2, r6
    mov     r1, r5
    mov     r0, r4
    pop     {r4, r5, r6, r7, r8, lr}
    b       COMMON_TYPE_NO_EFFECT_RANKUP
9:
    pop     {r4, r5, r6, r7, r8, pc}
.size donor_sap_sipper_well_baked_body, . - donor_sap_sipper_well_baked_body
