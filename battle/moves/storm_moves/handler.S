.section .text.storm_storm_hide, "ax", %progbits
.global storm_storm_check_hide_guard
.type storm_storm_check_hide_guard, %function
storm_storm_check_hide_guard:
    ldrh    ip, [r0, #0x38]
    ldr     r0, =846
    sub     ip, ip, r0
    cmp     ip, #2
    bxls    lr

    /* Non-storm users retain the displaced stock entry and body. */
    push    {r4, lr}
    b       BATTLE_TARGET_0CEF18
    .ltorg
.size storm_storm_check_hide_guard, . - storm_storm_check_hide_guard

.section .text.storm_storm_sun, "ax", %progbits
.global storm_storm_sun_ratio_guard
.type storm_storm_sun_ratio_guard, %function
storm_storm_sun_ratio_guard:
    ldrh    ip, [r0, #0x38]
    ldr     r0, =846
    sub     ip, ip, r0
    cmp     ip, #2
    bxls    lr

    /* Non-storm users retain the displaced stock entry and body. */
    push    {r4, r5, r6, lr}
    b       BATTLE_TARGET_0CE37C
    .ltorg
.size storm_storm_sun_ratio_guard, . - storm_storm_sun_ratio_guard
