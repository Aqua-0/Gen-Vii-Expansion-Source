    .section .text.runtime_post_hit_fixes, "ax", %progbits
    .balign 4

/*
 * Replacement event dispatcher entry.  Its frame is deliberately identical
 * to expanded_ability_event_factor_entry so the Neutralizing Gas skip tail remains
 * valid for blocked Ability factors.
 */
    .global runtime_post_hit_event_factor_entry
    .type runtime_post_hit_event_factor_entry, %function
runtime_post_hit_event_factor_entry:
    push    {r0, r1, r2, r3, lr}
    sub     sp, sp, #4
    mov     r0, r7
    bl      expanded_ability_gas_blocks_factor
    cmp     r0, #0
    bne     expanded_ability_drive_gas_skip_entry
    mov     r0, r7
    ldr     r1, [sp, #36]
    ldr     r2, [sp, #8]
    bl      runtime_post_hit_event_dispatch
    cmp     r0, #0
    beq     runtime_post_hit_event_exit
    add     sp, sp, #4
    pop     {r0, r1, r2, r3, lr}
    ldr     r0, [r7, #0x18]
    ldr     r8, [r7, #0x08]
    b       EVENT_FACTOR_CONTINUE
runtime_post_hit_event_exit:
    add     sp, sp, #4
    pop     {r0, r1, r2, r3, lr}
    b       EVENT_FACTOR_EXIT
    .size runtime_post_hit_event_factor_entry, .-runtime_post_hit_event_factor_entry

    .global runtime_post_hit_event_dispatch
    .type runtime_post_hit_event_dispatch, %function
runtime_post_hit_event_dispatch:
    push    {r4, r5, r6, r7, r8, r9, r10, r11, lr}
    sub     sp, sp, #4
    mov     r4, r0                  /* factor */
    mov     r5, r1                  /* battle state */
    mov     r6, r2                  /* event */
    ldrb    r0, [r4, #0x10]
    cmp     r0, #FINAL_FACTOR_MOVE
    beq     runtime_post_hit_move
    cmp     r0, #FINAL_FACTOR_ABILITY
    bne     runtime_post_hit_parent
    ldrh    r7, [r4, #0x38]        /* Ability ID */
    ldrb    r8, [r4, #0x3a]        /* factor owner */
    ldr     ip, =259
    cmp     r7, ip
    beq     after_hit_quick_draw
    ldr     ip, =305
    cmp     r7, ip
    beq     after_hit_toxic_chain
    ldr     ip, =310
    cmp     r7, ip
    beq     after_hit_poison_puppeteer
    b       runtime_ability_window_dispatch

runtime_post_hit_move:
    ldrh    r7, [r4, #0x38]        /* move ID */
    ldrb    r8, [r4, #0x3a]        /* factor owner */

    ldr     ip, =746
    cmp     r7, ip
    beq     after_hit_jaw_lock
    ldr     ip, =807
    cmp     r7, ip
    beq     after_hit_burning_jealousy
    ldr     ip, =827
    cmp     r7, ip
    beq     after_hit_dire_claw
    ldr     ip, =889
    cmp     r7, ip
    beq     after_hit_rage_fist
    ldr     ip, =903
    cmp     r7, ip
    beq     after_hit_syrup_bomb
    ldr     ip, =914
    cmp     r7, ip
    beq     after_hit_alluring_voice
    b       runtime_post_hit_parent
    .ltorg

runtime_post_hit_suppress:
    mov     r0, #0
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, r8, r9, r10, r11, pc}

runtime_post_hit_parent:
    mov     r0, r4
    mov     r1, r5
    mov     r2, r6
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, r8, r9, r10, r11, lr}
    b       expanded_ability_event_dispatch
