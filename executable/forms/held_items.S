.syntax unified
.arm

/*
 * Held-item form additions for the selected executable.
 *
 * This function replaces the first instruction of
 * the held item form check.  It handles post-Gen-VII species and
 * falls through to the original function at +4 for every stock species.
 *
 * Entry:
 *   r0 = species (MonsNo)
 *   r1 = held item ID
 *   r2 = output FormNo*
 *
 * The displaced instruction is `push {r4, r5}`.  It is reproduced here so
 * the direct custom return and the stock continuation share the original
 * stack contract.
 */
.section .text
.global item_hold_form_resolver
.type item_hold_form_resolver, %function
item_hold_form_resolver:
    push    {r4, r5}
    adr     r4, hold_form_routes
    mov     r5, #7
    mov     r12, #0

1:
    ldrh    r3, [r4]
    cmp     r3, r0
    bne     2f
    mov     r12, #1
    ldrh    r3, [r4, #2]
    cmp     r3, r1
    bne     2f
    ldrb    r3, [r4, #4]
    strb    r3, [r2]
    mov     r0, #1
    pop     {r4, r5}
    bx      lr

2:
    add     r4, r4, #6
    subs    r5, r5, #1
    bne     1b
    cmp     r12, #0
    beq     3f

    /* A routed species without its form item always returns to base form. */
    mov     r3, #0
    strb    r3, [r2]
    mov     r0, #1
    pop     {r4, r5}
    bx      lr

3:
    /* Continue after the displaced stock push. */
    b       RESUME_HELD_FORM
.size item_hold_form_resolver, . - item_hold_form_resolver

.balign 2
.global hold_form_routes
hold_form_routes:
    /* species, item, form, padding */
    .hword  483, 966
    .byte   1, 0
    .hword  484, 967
    .byte   1, 0
    .hword  888, 963
    .byte   1, 0
    .hword  889, 964
    .byte   1, 0
    .hword  1017, 968
    .byte   1, 0
    .hword  1017, 969
    .byte   2, 0
    .hword  1017, 970
    .byte   3, 0

