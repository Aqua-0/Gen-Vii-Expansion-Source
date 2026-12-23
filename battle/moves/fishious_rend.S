.section .text.damage_bite, "ax", %progbits
.global damage_fishious_rend_bite
.type damage_fishious_rend_bite, %function
damage_fishious_rend_bite:
    /*
     * Extend the bite check's eight-entry stock bite list.  The
     * displaced instruction initializes that stock table length.
     */
    ldr     ip, =755
    cmp     r0, ip
    moveq   r0, #1
    bxeq    lr
    mov     r2, #8
    b       BITE_TABLE_CONTINUE
    .ltorg
.size damage_fishious_rend_bite, . - damage_fishious_rend_bite
