.section .text.entry_ability_unseen_fist, "ax", %progbits
.global entry_ability_unseen_fist_gate
.type entry_ability_unseen_fist_gate, %function
entry_ability_unseen_fist_gate:
    push    {r0, r1, r2, r3, ip, lr}
    mov     r0, r2
    mov     r1, #BPP_EFFECTIVE_ABILITY
    bl      READ_BATTLER_FIELD
    sub     r0, r0, #0x100
    cmp     r0, #4
    bne     entry_ability_unseen_original

    ldr     r0, [sp, #4]
    ldrh    r0, [r0]
    mov     r1, #WAZA_FLAG_CONTACT
    bl      CHECK_MOVE_FLAG
    cmp     r0, #0
    pop     {r0, r1, r2, r3, ip, lr}
    bxne    lr
    .word   0xe92d4fff             /* displaced push {r0-r11, lr} */
    b       PROTECT_CHECK_CONTINUE

entry_ability_unseen_original:
    pop     {r0, r1, r2, r3, ip, lr}
    .word   0xe92d4fff             /* displaced push {r0-r11, lr} */
    b       PROTECT_CHECK_CONTINUE
.size entry_ability_unseen_fist_gate, . - entry_ability_unseen_fist_gate
