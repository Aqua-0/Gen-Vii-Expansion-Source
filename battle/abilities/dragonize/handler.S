.section .text.dragonize_type, "ax", %progbits
.global donor_normalize_dragonize_type
.type donor_normalize_dragonize_type, %function
donor_normalize_dragonize_type:
    push    {r4, r5, r6, r7, r8, lr}
    ldrh    r7, [r0, #0x38]
    mov     r5, r2
    mov     r4, r3
    mov     r0, #0
    str     r0, [r4]

    mov     r0, #18
    bl      READ_EVENT_FIELD
    uxth    r6, r0

    mov     r0, #2
    bl      READ_EVENT_FIELD
    cmp     r0, r5
    bne     9f

    /* Normalize (96) preserves its stock any-type-to-Normal behavior. */
    cmp     r7, #96
    moveq   r8, #0
    beq     7f

    /* Dragonize (312) only converts a currently Normal-type move. */
    sub     r0, r7, #0x100
    cmp     r0, #56
    bne     9f
    mov     r0, #25
    bl      READ_EVENT_FIELD
    cmp     r0, #0
    bne     9f
    mov     r8, #15

7:
    mov     r0, r6
    bl      IS_Z_MOVE
    cmp     r0, #0
    bne     9f

    mov     r1, r8
    mov     r0, #25
    bl      WRITE_EVENT_FIELD
    str     r0, [r4]
9:
    pop     {r4, r5, r6, r7, r8, pc}
.size donor_normalize_dragonize_type, . - donor_normalize_dragonize_type

.section .text.dragonize_power, "ax", %progbits
.global donor_normalize_dragonize_power
.type donor_normalize_dragonize_power, %function
donor_normalize_dragonize_power:
    push    {r4, r5, r6, r7, r8, lr}
    ldrh    r7, [r0, #0x38]
    mov     r5, r3
    mov     r4, r2

    mov     r0, #18
    bl      READ_EVENT_FIELD
    uxth    r6, r0

    mov     r0, #3
    bl      READ_EVENT_FIELD
    cmp     r0, r4
    bne     9f

    cmp     r7, #96
    moveq   r8, #0
    beq     7f
    sub     r0, r7, #0x100
    cmp     r0, #56
    moveq   r8, #15
    bne     9f

7:
    mov     r0, #25
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     9f

    mov     r0, r6
    bl      IS_Z_MOVE
    cmp     r0, #0
    bne     9f

    ldr     r0, [r5]
    cmp     r0, #0
    beq     9f

    pop     {r4, r5, r6, r7, r8, lr}
    mov     r0, #53
    ldr     r1, =0x1333
    b       SCALE_EVENT_FIELD
9:
    pop     {r4, r5, r6, r7, r8, pc}
    .ltorg
.size donor_normalize_dragonize_power, . - donor_normalize_dragonize_power
