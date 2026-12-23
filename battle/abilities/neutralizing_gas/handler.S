/*
 * Load the relocated retail event-system singleton through its original CRO
 * literal, then inspect the live factor list.  This remains correct across
 * repeated battles, switches, fainting, Skill Swap, and CRO relocation.
 */
.global expanded_ability_neutralizing_gas_active
.type expanded_ability_neutralizing_gas_active, %function
expanded_ability_neutralizing_gas_active:
    push    {r4, lr}
1:
    adr     r0, 1b
    ldr     r1, =1b - REM_EVENT_SYSTEM_LITERAL
    sub     r0, r0, r1
    ldr     r0, [r0]
    cmp     r0, #0
    beq     3f
    ldr     r4, [r0, #4]
2:
    cmp     r4, #0
    beq     3f
    ldrb    r0, [r4, #0x10]
    cmp     r0, #REM_FACTOR_ABILITY
    ldrheq  r0, [r4, #0x38]
    cmpeq   r0, #256
    moveq   r0, #1
    popeq   {r4, pc}
    ldr     r4, [r4, #4]
    b       2b
3:
    mov     r0, #0
    pop     {r4, pc}
    .ltorg

/*
 * Neutralizing Gas exceptions are the Gas factor itself and the retained
 * form-defining mechanics which modern games treat as unsuppressible.
 */
.global expanded_ability_gas_blocks_factor
.type expanded_ability_gas_blocks_factor, %function
expanded_ability_gas_blocks_factor:
    push    {r4, lr}
    mov     r4, r0
    ldrb    r0, [r4, #0x10]
    cmp     r0, #REM_FACTOR_ABILITY
    bne     2f
    ldrh    r0, [r4, #0x38]
    bl      ability_ignores_neutralizing_gas
    cmp     r0, #0
    bne     2f
    bl      expanded_ability_neutralizing_gas_active
    pop     {r4, pc}
2:
    mov     r0, #0
    pop     {r4, pc}
    .ltorg

/*
 * Replacement event dispatcher entry.  Gas suppression applies to both new
 * and carried Ability factors; unrelated move/item/side/field factors still
 * delegate through the cumulative final dispatcher.
 */
.global expanded_ability_event_factor_entry
.type expanded_ability_event_factor_entry, %function
expanded_ability_event_factor_entry:
    push    {r0, r1, r2, r3, lr}
    sub     sp, sp, #4
    mov     r0, r7
    bl      expanded_ability_gas_blocks_factor
    cmp     r0, #0
    bne     expanded_ability_drive_gas_skip_entry
    mov     r0, r7
    ldr     r1, [sp, #36]
    ldr     r2, [sp, #8]
    bl      expanded_ability_event_dispatch
    cmp     r0, #0
    beq     expanded_ability_event_entry_exit
    add     sp, sp, #4
    pop     {r0, r1, r2, r3, lr}
    ldr     r0, [r7, #0x18]
    ldr     r8, [r7, #0x08]
    b       EVENT_FACTOR_CONTINUE
expanded_ability_event_entry_exit:
    add     sp, sp, #4
    pop     {r0, r1, r2, r3, lr}
    b       EVENT_FACTOR_EXIT
.size expanded_ability_event_factor_entry, . - expanded_ability_event_factor_entry

/*
 * Effective-Ability getter hook.  Canonical ability reads are deliberately
 * untouched so registration, form identity, and Gas exception checks retain
 * the real ID.
 */
.global expanded_ability_get_value_gate
.type expanded_ability_get_value_gate, %function
expanded_ability_get_value_gate:
    cmp     r1, #REM_BPP_ABILITY_EFFECTIVE
    bne     expanded_ability_get_value_original
    push    {r4, r5, r6, lr}
    mov     r4, r0
    bl      expanded_ability_neutralizing_gas_active
    cmp     r0, #0
    beq     2f
    mov     r0, r4
    mov     r1, #REM_BPP_ABILITY
    bl      expanded_ability_get_value_unhooked
    mov     r5, r0
    bl      ability_ignores_neutralizing_gas
    cmp     r0, #0
    movne   r0, r5
    bne     1f
    mov     r0, #0
1:
    pop     {r4, r5, r6, pc}
2:
    mov     r0, r4
    mov     r1, #REM_BPP_ABILITY_EFFECTIVE
    pop     {r4, r5, r6, lr}
expanded_ability_get_value_original:
    .word   0xe92d4070             /* displaced push {r4-r6, lr} */
    b       REM_GET_VALUE_CONTINUE

expanded_ability_get_value_unhooked:
    .word   0xe92d4070
    b       REM_GET_VALUE_CONTINUE
    .ltorg
.size expanded_ability_get_value_gate, . - expanded_ability_get_value_gate
