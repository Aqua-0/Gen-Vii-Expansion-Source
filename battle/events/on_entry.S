.section .text.effect_entry_fix, "ax", %progbits
.global effect_entry_handler
.type effect_entry_handler, %function
effect_entry_handler:
    ldrh    ip, [r0, #0x38]
    cmp     ip, #251
    bne     entry_ability_entry_handler
    push    {r4, r5, r6, lr}
    mov     r4, r1
    mov     r5, r2
    mov     r0, #FINAL_EVAR_POKEID
    bl      READ_EVENT_FIELD
    cmp     r0, r5
    bne     9f
    mov     r0, r4
    mov     r1, #HANDEX_TOKWIN_IN
    mov     r2, r5
    bl      RUN_BATTLE_EFFECT
    mov     r0, r4
    mov     r1, #FINAL_HANDEX_SIDE_REMOVE
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r6, r0
    mov     r0, #3                  /* Reflect + Light Screen */
    strb    r0, [r6, #4]
    mov     r0, #0
    strb    r0, [r6, #5]
    mov     r0, #2                  /* Aurora Veil (effect 17) */
    strb    r0, [r6, #6]
    mov     r0, #0
    strb    r0, [r6, #7]
    mov     r0, #5
    strb    r0, [r6, #8]
    mov     r0, r4
    mov     r1, r6
    bl      COMMIT_BATTLE_EFFECT
    mov     r0, r4
    mov     r1, #HANDEX_TOKWIN_OUT
    mov     r2, r5
    bl      RUN_BATTLE_EFFECT
9:
    pop     {r4, r5, r6, pc}
.size effect_entry_handler, . - effect_entry_handler
