.section .text.power_hard_press_capture, "ax", %progbits
.global power_hard_press_capture
.type power_hard_press_capture, %function
power_hard_press_capture:
    /*
     * Capture the registered sub-ID in the stock handler's otherwise-unused
     * saved r6. Wring Out and Crush Grip retain their original behavior.
     */
    push    {r4, r5, r6, lr}
    ldrh    r6, [r0, #0x38]
    b       HARD_PRESS_CAPTURE_CONTINUE
.size power_hard_press_capture, . - power_hard_press_capture

.section .text.power_hard_press_power, "ax", %progbits
.global power_hard_press_power
.type power_hard_press_power, %function
power_hard_press_power:
    /* Hard Press scales from 1..100; the two stock moves remain 1..120. */
    ldr     ip, =912
    cmp     r6, ip
    moveq   r0, #100
    movne   r0, #120
    b       HARD_PRESS_POWER_CONTINUE
    .ltorg
.size power_hard_press_power, . - power_hard_press_power
