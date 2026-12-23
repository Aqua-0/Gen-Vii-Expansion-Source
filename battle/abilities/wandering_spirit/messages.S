/* Keep both ability IDs available while building the exchange message and the
 * two replacement commands.
 */
unified_swap_ability:
    push    {r4, r5, r6, r7, r8, r9, lr}
    sub     sp, sp, #4
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    mov     r0, r4
    mov     r1, #FINAL_HANDEX_CHANGE_ABILITY
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r1, r0
    mov     r0, #0
    strb    r0, [r1, #4]
    strh    r7, [r1, #6]
    strb    r6, [r1, #8]
    strb    r0, [r1, #9]
    strb    r0, [r1, #10]
    mov r8,r1
    add r0,r8,#12
    ldr r1,=MSG_wandering
    mov r2,r5
    mov r3,#0
    mov ip,#0
    bl unified_init_message
    mov r1,r8
    mov     r0, r4
    bl      COMMIT_BATTLE_EFFECT
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, r8, r9, pc}



.ltorg

unified_expanded_ability_wandering_spirit:
    cmp     r6, #REM_EVENT_WAZA_DMG_REACTION
    bne     finish_ability_event
    bl      expanded_ability_real_contact_hit_on_owner
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #REM_EVAR_ATK
    bl      READ_EVENT_FIELD
    mov     r9, r0
    mov     r0, r5
    mov     r1, r9
    bl      LOOK_UP_BATTLER
    mov     r1, #REM_BPP_ABILITY
    bl      READ_BATTLER_FIELD
    mov     r10, r0
    mov     r0, r10
    bl      can_replace_ability
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    mov     r3, r10
    bl      unified_swap_ability
    mov     r0, r5
    mov     r1, r8
    mov     r2, r9
    mov     r3, #254
    bl      effect_push_ability
    b       finish_ability_event


.ltorg
