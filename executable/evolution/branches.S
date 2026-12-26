.syntax unified
.arm

.section .level_branch, "ax"
    b       additional_level_checks

.section .trade_branch, "ax"
    beq     trade_level

.text
/* The normal level check has already passed. Test the special route
 * first and let the next table entry handle the common form. */
additional_level_checks:
    cmp     r1, #46
    beq     amped
    cmp     r1, #52
    cmpne   r1, #58
    bne     check_progress

    /* EC % 100 == 0. Multiply by the inverse of 25, rotate out the
     * two factors of 2, then compare against UINT32_MAX / 100. */
    mov     r0, r6
    bl      read_constant
    ldr     r2, =0xc28f5c29
    mul     r3, r0, r2
    ldr     r2, =0x028f5c28
    cmp     r2, r3, ror #2
    blo     level_failed
    ldrh    r1, [r4, #2]
    cmp     r1, #0
    bne     check_known_move
    b       level_passed

    .ltorg

.section .branches, "ax"
/* Use the original nature even if a mint changed stat growth. */
amped:
    ldr     r0, [r6, #12]
    bl      read_nature
    ldr     r1, =0xb794a2
    mov     r1, r1, lsr r0
    tst     r1, #1
    beq     level_passed
    b       level_failed

/* Method 5 normally has a zero minimum level. */
trade_level:
    mov     r0, r9
    bl      read_level
    uxtb    r1, r8, ror #16
    cmp     r0, r1
    bhs     trade_passed
    b       trade_next
