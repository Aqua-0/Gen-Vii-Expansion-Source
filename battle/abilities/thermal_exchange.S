/* Reject burn through the status check. A damaging Fire hit uses a separate
 * event to queue the Attack boost.
 */
expanded_ability_thermal_exchange:
    cmp     r6, #REM_EVENT_ADDSICK_CHECKFAIL
    beq     1f
    cmp     r6, #REM_EVENT_WAZA_DMG_REACTION
    bne     finish_ability_event
    bl      expanded_ability_real_hit_on_owner
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #REM_EVAR_WAZA_TYPE
    bl      READ_EVENT_FIELD
    cmp     r0, #REM_TYPE_FIRE
    bne     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    mov     r3, #1
    bl      queue_stat_change
    b       finish_ability_event
1:
    mov     r0, #REM_EVAR_DEF
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_ability_event
    mov     r0, #REM_EVAR_SICKID
    bl      READ_EVENT_FIELD
    cmp     r0, #REM_SICK_BURN
    bne     finish_ability_event
    mov     r0, #REM_EVAR_FAIL
    mov     r1, #1
    bl      WRITE_EVENT_FIELD
    b       finish_ability_event
