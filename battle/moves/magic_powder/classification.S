.section .text.terrain_powder, "ax", %progbits
.global terrain_magic_powder_classification
.type terrain_magic_powder_classification, %function
terrain_magic_powder_classification:
    /*
     * The powder check backs Grass-type, Overcoat, and Safety
     * Goggles powder immunity.  Extend its six-entry stock classification.
     */
    ldr     ip, =750
    cmp     r0, ip
    moveq   r0, #1
    bxeq    lr
    mov     r2, #6
    b       POWDER_TABLE_CONTINUE
    .ltorg
.size terrain_magic_powder_classification, . - terrain_magic_powder_classification
