/* ------------------------------------------------------------------------- */
/* Scarlet/Violet and DLC Ability behavior.                                  */

expanded_ability_lingering_aroma:
    cmp     r6, #REM_EVENT_WAZA_DMG_REACTION
    bne     finish_ability_event
    bl      expanded_ability_real_contact_hit_on_owner
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #REM_EVAR_ATK
    bl      READ_EVENT_FIELD
    mov     r9, r0
    cmp     r9, r8
    beq     finish_ability_event
    mov     r0, r5
    mov     r1, r9
    bl      LOOK_UP_BATTLER
    mov     r1, #REM_BPP_ABILITY
    bl      READ_BATTLER_FIELD
    bl      can_replace_ability
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    mov     r2, r9
    ldr     r3, =268
    bl      effect_push_ability
    b       finish_ability_event
    .ltorg
