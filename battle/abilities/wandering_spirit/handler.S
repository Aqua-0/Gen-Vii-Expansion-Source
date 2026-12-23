/* A direct contact hit identifies the attacker. Validate its ability before
 * queuing either half of the exchange.
 */
expanded_ability_wandering_spirit:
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
    bl      effect_push_ability
    mov     r0, r5
    mov     r1, r8
    mov     r2, r9
    mov     r3, #254
    bl      effect_push_ability
    b       finish_ability_event
