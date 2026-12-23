/* Status rejection writes the failure field. The Ghost damage adjustment uses
 * the separate defense event.
 */
expanded_ability_purifying_salt:
    cmp     r6, #REM_EVENT_ADDSICK_CHECKFAIL
    beq     1f
    cmp     r6, #REM_EVENT_DEFENDER_GUARD
    bne     finish_ability_event
    mov     r0, #REM_EVAR_DEF
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_ability_event
    mov     r0, #REM_EVAR_WAZA_TYPE
    bl      READ_EVENT_FIELD
    cmp     r0, #REM_TYPE_GHOST
    bne     finish_ability_event
    mov     r0, #REM_EVAR_RATIO
    mov     r1, #0x2000
    bl      SCALE_EVENT_FIELD
    b       finish_ability_event
1:
    mov     r0, #REM_EVAR_DEF
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_ability_event
    mov     r0, #REM_EVAR_FAIL
    mov     r1, #1
    bl      WRITE_EVENT_FIELD
    b       finish_ability_event
