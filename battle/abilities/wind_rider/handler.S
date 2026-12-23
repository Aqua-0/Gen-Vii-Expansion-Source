/* Wind immunity and the side effect check enter separately. Both can reach the
 * holder's Attack boost.
 */
expanded_ability_wind_rider:
    cmp     r6, #REM_EVENT_NOEFFECT_ABILITY
    beq     1f
    cmp     r6, #REM_EVENT_CHECK_SIDEEFF_PARAM
    bne     finish_ability_event
    mov     r0, #REM_EVAR_SIDE_EFFECT
    bl      READ_EVENT_FIELD
    cmp     r0, #REM_SIDE_TAILWIND
    bne     finish_ability_event
    mov     r0, #REM_EVAR_SIDE
    bl      READ_EVENT_FIELD
    mov     r9, r0
    mov     r0, r8
    bl      FIND_BATTLER_TRAINER
    and     r0, r0, #1
    cmp     r0, r9
    bne     finish_ability_event
    b       2f
1:
    mov     r0, #REM_EVAR_DEF
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_ability_event
    bl      expanded_ability_current_move_is_wind
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #REM_EVAR_NOEFFECT
    mov     r1, #1
    bl      WRITE_EVENT_FIELD
2:
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    mov     r3, #1
    bl      queue_stat_change
    b       finish_ability_event
