/*
 * event registration returns the newly-created synthetic factor in r0.  Attach
 * As One's Unnerve callback here, before the factor can miss the MEMBER_IN
 * event that caused its own registration.  This helper also performs the
 * displaced caller stack cleanup.
 */
expanded_ability_registration_post_add:
    cmp     r0, #0
    beq     3f
    ldr     ip, =266
    cmp     r5, ip
    beq     1f
    ldr     ip, =267
    cmp     r5, ip
    bne     3f
1:
expanded_ability_as_one_registration_anchor:
    adr     r1, expanded_ability_as_one_registration_anchor
    ldr     r2, expanded_ability_as_one_registration_delta
    add     r1, r1, r2
    str     r1, [r0, #0x0c]
3:
    add     sp, sp, #16
    bx      lr
.align 2
expanded_ability_as_one_registration_delta:
    .word   expanded_ability_as_one_skip_check - expanded_ability_as_one_registration_anchor

    .ltorg
