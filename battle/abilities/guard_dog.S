/* The push-out event checks the defender. The stat event checks the target and
 * cause before replacing an Intimidate drop with an Attack boost.
 */
expanded_ability_guard_dog:
    cmp     r6, #REM_EVENT_CHECK_PUSHOUT
    beq     1f
    cmp     r6, #REM_EVENT_RANKEFF_LAST_CHECK
    bne     finish_ability_event
    mov     r0, #REM_EVAR_POKEID
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_ability_event
    mov     r0, #REM_EVAR_RANK_CAUSE
    bl      READ_EVENT_FIELD
    cmp     r0, #1                  /* Intimidate */
    bne     finish_ability_event
    mov     r0, #REM_EVAR_VOLUME
    bl      READ_EVENT_FIELD
    cmp     r0, #0
    bge     finish_ability_event
    mov     r0, #REM_EVAR_FAIL
    mov     r1, #1
    bl      WRITE_EVENT_FIELD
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
    mov     r0, #REM_EVAR_FAIL
    mov     r1, #1
    bl      WRITE_EVENT_FIELD
    b       finish_ability_event
