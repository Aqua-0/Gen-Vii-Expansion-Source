/* ------------------------------------------------------------------------- */
/* Local Pokémon Champions Ability behavior.                                 */

expanded_ability_piercing_drill:
    cmp     r6, #REM_EVENT_NOEFFECT_MAMORU
    beq     1f
    cmp     r6, #REM_EVENT_WAZA_DMG_PROC3
    bne     finish_ability_event
    ldr     r0, [r4, #0x1c]
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #0
    str     r0, [r4, #0x1c]
    mov     r0, #REM_EVAR_RATIO
    mov     r1, #0x0400
    bl      SCALE_EVENT_FIELD
    b       finish_ability_event
1:
    bl      attacker_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
    bl      expanded_ability_current_move_is_contact
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #REM_EVAR_NOEFFECT
    bl      READ_EVENT_FIELD
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #REM_EVAR_NOEFFECT
    mov     r1, #0
    bl      WRITE_EVENT_FIELD
    mov     r0, #1
    str     r0, [r4, #0x1c]
    b       finish_ability_event
