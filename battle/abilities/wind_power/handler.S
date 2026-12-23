/* Filter incoming hits by the wind flag. The power event checks that the
 * charged holder is the attacker.
 */
expanded_ability_wind_power:
    cmp     r6, #REM_EVENT_WAZA_DMG_REACTION
    beq     1f
    cmp     r6, #REM_EVENT_WAZA_POWER
    bne     finish_ability_event
    ldr     r0, [r4, #0x1c]
    cmp     r0, #0
    beq     finish_ability_event
    bl      attacker_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #REM_EVAR_WAZA_TYPE
    bl      READ_EVENT_FIELD
    cmp     r0, #REM_TYPE_ELECTRIC
    bne     finish_ability_event
    mov     r0, #REM_EVAR_RATIO
    mov     r1, #0x2000
    bl      SCALE_EVENT_FIELD
    mov     r0, #0
    str     r0, [r4, #0x1c]
    b       finish_ability_event
1:
    bl      expanded_ability_real_hit_on_owner
    cmp     r0, #0
    beq     finish_ability_event
    bl      expanded_ability_current_move_is_wind
    cmp     r0, #0
    movne   r0, #1
    strne   r0, [r4, #0x1c]
    b       finish_ability_event
