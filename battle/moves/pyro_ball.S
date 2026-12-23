.section .text.storm_bulletproof, "ax", %progbits
.global storm_bulletproof_pyro_ball
.type storm_bulletproof_pyro_ball, %function
storm_bulletproof_pyro_ball:
    /*
     * The projectile check has already loaded its retail table pointer into
     * r1.  Add Pyro Ball's pinned modern bullet classification before the
     * ordinary 24-entry stock lookup.
     */
    ldr     ip, =780
    cmp     r0, ip
    moveq   r0, #1
    bxeq    lr

    /* Displaced retail instruction and continuation. */
    mov     r2, #24
    b       FINAL_BULLET_TABLE_CONTINUE
    .ltorg
.size storm_bulletproof_pyro_ball, . - storm_bulletproof_pyro_ball
