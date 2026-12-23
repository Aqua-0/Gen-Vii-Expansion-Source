.section .text.power_reckless, "ax", %progbits
.global power_reckless_crash_moves
.type power_reckless_crash_moves, %function
power_reckless_crash_moves:
    /*
     * Reckless's stock handler recognizes Jump Kick and High Jump Kick by
     * identity because their common record has no recoil ratio. Add the two
     * modern half-max-HP crash moves to the same classification.
     */
    ldr     ip, =853
    cmp     r4, ip
    beq     8f
    ldr     ip, =916
    cmp     r4, ip
    beq     8f

    /* Displaced stock comparison; stock IDs 26 and 136 remain unchanged. */
    cmp     r4, #26
    b       RECKLESS_STOCK_CONTINUE
8:
    b       RECKLESS_SUCCESS
    .ltorg
.size power_reckless_crash_moves, . - power_reckless_crash_moves
