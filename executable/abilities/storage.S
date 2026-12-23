.syntax unified
.arm

/*
 * Canonical ninth-bit Ability storage for the selected executable.
 *
 * Personal records use bits 0..2 of their existing padding byte at +0x53.
 * Decrypted PK7 block A uses bit 4 of the existing Ability-number byte at
 * +0x0d (absolute decrypted PK7 offset 0x15).  Bits 0..2 remain the stock
 * first/second/hidden Ability flags.
 */
.section .text
.global personal_ability_get
.type personal_ability_get, %function
personal_ability_get:
    ldr     r2, [r0, #8]
    sub     r1, r1, #26
    add     r3, r2, r1
    ldrb    r0, [r3, #0x18]
    ldrb    r2, [r2, #0x53]
    mov     r3, #1
    tst     r2, r3, lsl r1
    orrne   r0, r0, #0x100
    pop     {r4, pc}
.size personal_ability_get, . - personal_ability_get

.balign 16
.global pk7_ability_get
.type pk7_ability_get, %function
pk7_ability_get:
    ldrb    r4, [r0, #0x0c]
    ldrb    r0, [r0, #0x0d]
    tst     r0, #0x10
    orrne   r4, r4, #0x100
    bx      lr
.size pk7_ability_get, . - pk7_ability_get

.balign 16
.global pk7_ability_set
.type pk7_ability_set, %function
pk7_ability_set:
    strb    r4, [r0, #0x0c]
    ldrb    r1, [r0, #0x0d]
    bic     r1, r1, #0x10
    tst     r4, #0x100
    orrne   r1, r1, #0x10
    strb    r1, [r0, #0x0d]
    bx      lr
.size pk7_ability_set, . - pk7_ability_set
