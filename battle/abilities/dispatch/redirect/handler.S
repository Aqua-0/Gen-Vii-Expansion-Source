/* ------------------------------------------------------------------------- */
/* Ability registration and narrow global interaction wrappers.              */

.section .text.effect_ability_alias, "ax", %progbits
.global effect_ability_dispatch
.type effect_ability_dispatch, %function
effect_ability_dispatch:
    ldrb    r0, [r8, r4, lsl #3]
    ldr     ip, =279
    cmp     r5, ip
    cmpeq   r0, #45                /* Commander -> Sand Stream event table */
    beq     ABILITY_DISPATCH_CONTINUE
    b       entry_ability_ability_dispatch
    .ltorg
.size effect_ability_dispatch, . - effect_ability_dispatch

.section .text.effect_redirect, "ax", %progbits
.global effect_attacker_ignores_redirection
.type effect_attacker_ignores_redirection, %function
effect_attacker_ignores_redirection:
    push    {r4, lr}
    mov     r4, r0
    bl      entry_ability_attacker_ignores_redirection
    cmp     r0, #0
    popne   {r4, pc}
    mov     r0, #FINAL_EVAR_WAZAID
    bl      READ_EVENT_FIELD
    ldr     ip, =745
    cmp     r0, ip
    moveq   r0, #1
    movne   r0, #0
    pop     {r4, pc}

.global effect_move_redirection_gate
.type effect_move_redirection_gate, %function
effect_move_redirection_gate:
    push    {r0, r1, r2, r3, ip, lr}
    mov     r0, r1
    bl      effect_attacker_ignores_redirection
    cmp     r0, #0
    pop     {r0, r1, r2, r3, ip, lr}
    bxne    lr
    .word   0xe92d41f0
    b       FINAL_FOLLOW_ME_CONTINUE

.global effect_ability_redirection_gate
.type effect_ability_redirection_gate, %function
effect_ability_redirection_gate:
    push    {r0, r1, r2, r3, ip, lr}
    mov     r0, r1
    bl      effect_attacker_ignores_redirection
    cmp     r0, #0
    pop     {r0, r1, r2, r3, ip, lr}
    bxne    lr
    ldrh    ip, [r0, #0x38]
    cmp     ip, #31
    .word   0x092d41f0
    beq     FINAL_LIGHTNING_ROD_CONTINUE
    .word   0xe92d41f0
    b       FINAL_STORM_DRAIN_CONTINUE
    .ltorg
.size effect_attacker_ignores_redirection, . - effect_attacker_ignores_redirection
