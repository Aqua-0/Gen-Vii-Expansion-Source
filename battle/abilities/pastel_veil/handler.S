/* Entry and ability changes handle existing poison. The status check prevents
 * a new application to an ally.
 */
expanded_ability_pastel_veil:
    cmp     r6, #REM_EVENT_MEMBER_IN
    beq     1f
    cmp     r6, #REM_EVENT_CHANGE_ABILITY_AFTER
    beq     1f
    cmp     r6, #REM_EVENT_ADDSICK_CHECKFAIL
    bne     finish_ability_event
    mov     r0, #REM_EVAR_DEF
    bl      READ_EVENT_FIELD
    mov     r9, r0
    ldr     r0, [r5, #4]
    mov     r1, r8
    mov     r2, r9
    bl      ARE_ALLIES
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #REM_EVAR_SICKID
    bl      READ_EVENT_FIELD
    cmp     r0, #REM_SICK_POISON
    bne     finish_ability_event
    mov     r0, #REM_EVAR_FAIL
    mov     r1, #1
    bl      WRITE_EVENT_FIELD
    b       finish_ability_event
1:
    mov     r0, r4
    mov     r1, r5
    mov     r2, r8
    bl      entry_ability_pastel_veil_entry
    b       finish_ability_event
