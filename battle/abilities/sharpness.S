.section .text.ability_handler, "ax", %progbits
.global donor_steelworker_sharpness_handler
.type donor_steelworker_sharpness_handler, %function
donor_steelworker_sharpness_handler:
    push    {r4, r5, r6, lr}
    ldrh    r5, [r0, #0x38]
    mov     r4, r2

    mov     r0, #3
    bl      READ_EVENT_FIELD
    cmp     r0, r4
    bne     9f

    sub     r6, r5, #0x100

    /* Sharpness (292): any move carrying the pinned SV slicing flag. */
    cmp     r6, #36
    bne     1f
    mov     r0, #18
    bl      READ_EVENT_FIELD
    uxth    r0, r0
    adr     r1, sharpness_move_ids
    mov     r2, #26
0:
    ldrh    r3, [r1], #2
    cmp     r0, r3
    beq     8f
    subs    r2, r2, #1
    bne     0b
    b       9f

1:
    mov     r0, #25
    bl      READ_EVENT_FIELD

    /* Steelworker (200): Steel, 1.5x. */
    cmp     r5, #200
    cmpeq   r0, #8
    beq     8f

    /* Transistor (262): Electric, 1.3x. */
    cmp     r6, #6
    cmpeq   r0, #12
    beq     7f

    /* Dragon's Maw (263): Dragon, 1.5x. */
    cmp     r6, #7
    cmpeq   r0, #15
    beq     8f

    /* Rocky Payload (276): Rock, 1.5x. */
    cmp     r6, #20
    cmpeq   r0, #5
    beq     8f

    /* Fire Mane (316): Fire, 1.5x. */
    cmp     r6, #60
    cmpeq   r0, #9
    bne     9f

8:
    mov     r1, #0x1800
    b       6f
7:
    ldr     r1, =0x14cd
6:
    mov     r0, #57
    bl      SCALE_EVENT_FIELD
9:
    pop     {r4, r5, r6, pc}
    .ltorg
    .align 2
sharpness_move_ids:
    .hword 15, 75, 163, 210, 314, 332, 348, 400, 403, 404
    .hword 427, 440, 533, 534, 548, 669, 781, 830, 845, 860
    .hword 869, 875, 891, 895, 910, 911
.size donor_steelworker_sharpness_handler, . - donor_steelworker_sharpness_handler
