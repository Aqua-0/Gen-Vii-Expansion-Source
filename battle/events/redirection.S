.section .text.entry_ability_redirect_helper, "ax", %progbits
.global entry_ability_attacker_ignores_redirection
.type entry_ability_attacker_ignores_redirection, %function
entry_ability_attacker_ignores_redirection:
    push    {r4, lr}
    mov     r4, r0
    mov     r0, #EVAR_POKEID_ATK
    bl      READ_EVENT_FIELD
    mov     r1, r0
    mov     r0, r4
    bl      LOOK_UP_BATTLER
    mov     r1, #BPP_EFFECTIVE_ABILITY
    bl      READ_BATTLER_FIELD
    cmp     r0, #239
    cmpne   r0, #242
    moveq   r0, #1
    movne   r0, #0
    pop     {r4, pc}
.size entry_ability_attacker_ignores_redirection, . - entry_ability_attacker_ignores_redirection

.section .text.entry_ability_move_redirect, "ax", %progbits
.global entry_ability_move_redirection_gate
.type entry_ability_move_redirection_gate, %function
entry_ability_move_redirection_gate:
    push    {r0, r1, r2, r3, ip, lr}
    mov     r0, r1
    bl      entry_ability_attacker_ignores_redirection
    cmp     r0, #0
    pop     {r0, r1, r2, r3, ip, lr}
    bxne    lr
    .word   0xe92d41f0             /* displaced push {r4-r8, lr} */
    b       FOLLOW_ME_CONTINUE
.size entry_ability_move_redirection_gate, . - entry_ability_move_redirection_gate

.section .text.entry_ability_ability_redirect, "ax", %progbits
.global entry_ability_ability_redirection_gate
.type entry_ability_ability_redirection_gate, %function
entry_ability_ability_redirection_gate:
    push    {r0, r1, r2, r3, ip, lr}
    mov     r0, r1
    bl      entry_ability_attacker_ignores_redirection
    cmp     r0, #0
    pop     {r0, r1, r2, r3, ip, lr}
    bxne    lr

    ldrh    ip, [r0, #0x38]
    cmp     ip, #31
    .word   0x092d41f0             /* pusheq {r4-r8, lr} */
    beq     LIGHTNING_ROD_CONTINUE
    .word   0xe92d41f0             /* displaced Storm Drain push */
    b       STORM_DRAIN_CONTINUE
.size entry_ability_ability_redirection_gate, . - entry_ability_ability_redirection_gate
