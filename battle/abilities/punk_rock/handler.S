/* Use the sound flag on both paths. The holder can boost its outgoing sound
 * move or reduce incoming sound damage.
 */
expanded_ability_punk_rock:
    cmp     r6, #REM_EVENT_WAZA_POWER
    beq     1f
    cmp     r6, #REM_EVENT_DEFENDER_GUARD
    bne     finish_ability_event
    mov     r0, #REM_EVAR_DEF
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_ability_event
    bl      expanded_ability_current_move_is_sound
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #REM_EVAR_RATIO
    mov     r1, #0x2000
    bl      SCALE_EVENT_FIELD
    b       finish_ability_event
1:
    bl      attacker_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
    bl      expanded_ability_current_move_is_sound
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #EVAR_WAZA_POWER_RATIO
    ldr     r1, =0x14cd
    bl      SCALE_EVENT_FIELD
    b       finish_ability_event
    .ltorg
