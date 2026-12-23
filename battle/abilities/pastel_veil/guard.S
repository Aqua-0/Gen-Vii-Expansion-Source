.section .text.entry_ability_pastel_guard, "ax", %progbits
.global entry_ability_pastel_guard
.type entry_ability_pastel_guard, %function
entry_ability_pastel_guard:
    ldrh    ip, [r0, #0x38]
    sub     ip, ip, #0x100
    cmp     ip, #1
    bne     entry_ability_sweet_guard_original

    push    {r4, r5, r6, r7, r8, lr}
    mov     r4, r1
    mov     r5, r2
    mov     r6, r3
    mov     r0, #EVAR_POKEID_DEF
    bl      READ_EVENT_FIELD
    mov     r7, r0
    ldr     r0, [r4, #4]
    mov     r1, r5
    mov     r2, r7
    bl      ARE_ALLIES
    cmp     r0, #0
    beq     9f
    mov     r0, r4
    mov     r1, r7
    mov     r2, #WAZASICK_DOKU
    bl      BLOCK_STATUS_APPLICATION
    str     r0, [r6]
9:
    pop     {r4, r5, r6, r7, r8, pc}

entry_ability_sweet_guard_original:
    .word   0xe92d41f0             /* displaced push {r4-r8, lr} */
    b       SWEET_VEIL_GUARD_CONTINUE
.size entry_ability_pastel_guard, . - entry_ability_pastel_guard

.section .text.entry_ability_pastel_failed, "ax", %progbits
.global entry_ability_pastel_failed
.type entry_ability_pastel_failed, %function
entry_ability_pastel_failed:
    ldrh    ip, [r0, #0x38]
    sub     ip, ip, #0x100
    cmp     ip, #1
    bne     entry_ability_sweet_failed_original

    push    {r4, r5, r6, r7, r8, lr}
    mov     r4, r3
    mov     r5, r1
    mov     r6, r2
    mov     r0, #EVAR_POKEID_DEF
    bl      READ_EVENT_FIELD
    mov     r7, r0
    ldr     r0, [r5, #4]
    mov     r1, r6
    mov     r2, r7
    bl      ARE_ALLIES
    cmp     r0, #0
    beq     9f
    ldr     r0, [r4]
    cmp     r0, #0
    beq     9f

    mov     r0, r5
    mov     r1, #HANDEX_TOKWIN_IN
    mov     r2, r6
    bl      RUN_BATTLE_EFFECT

    mov     r0, r5
    mov     r1, #HANDEX_MESSAGE
    mov     r2, r6
    bl      BEGIN_BATTLE_EFFECT
    mov     r8, r0
    add     r0, r8, #4
    mov     r1, #BTL_STRTYPE_SET
    ldr     r2, =BTL_STRID_SET_NO_EFFECT
    bl      SET_EFFECT_MESSAGE
    add     r0, r8, #4
    mov     r1, r7
    bl      APPEND_EFFECT_MESSAGE_ARG
    mov     r0, r5
    mov     r1, r8
    bl      COMMIT_BATTLE_EFFECT

    mov     r0, r5
    mov     r1, #HANDEX_TOKWIN_OUT
    mov     r2, r6
    bl      RUN_BATTLE_EFFECT
    mov     r0, #0
    str     r0, [r4]
9:
    pop     {r4, r5, r6, r7, r8, pc}

entry_ability_sweet_failed_original:
    .word   0xe92d47f0             /* displaced push {r4-r10, lr} */
    b       SWEET_VEIL_FAILED_CONTINUE
    .ltorg
.size entry_ability_pastel_failed, . - entry_ability_pastel_failed

.section .text.pastel_veil_sleep_check, "ax", %progbits
.global pastel_veil_sleep_check
.type pastel_veil_sleep_check, %function
pastel_veil_sleep_check:
    ldrh    ip, [r0, #0x38]
    sub     ip, ip, #0x100
    cmp     ip, #1
    bxeq    lr
    .word   0xe92d4070             /* displaced push {r4-r6, lr} */
    b       SWEET_VEIL_SLEEP_CONTINUE
.size pastel_veil_sleep_check, . - pastel_veil_sleep_check
