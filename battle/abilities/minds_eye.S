expanded_ability_minds_eye:
    cmp     r6, #REM_EVENT_CHECK_AFFINITY
    beq     1f
    cmp     r6, #REM_EVENT_WAZA_HIT_RANK
    beq     2f
    cmp     r6, #REM_EVENT_RANKEFF_LAST_CHECK
    bne     finish_ability_event
    mov     r0, #REM_EVAR_POKEID
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_ability_event
    mov     r0, #REM_EVAR_STATUS_TYPE
    bl      READ_EVENT_FIELD
    cmp     r0, #6                  /* accuracy rank */
    bne     finish_ability_event
    mov     r0, #REM_EVAR_VOLUME
    bl      READ_EVENT_FIELD
    cmp     r0, #0
    bge     finish_ability_event
    mov     r0, #REM_EVAR_FAIL
    mov     r1, #1
    bl      WRITE_EVENT_FIELD
    b       finish_ability_event
1:
    bl      attacker_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #24                 /* BTL_EVAR_POKE_TYPE */
    bl      READ_EVENT_FIELD
    cmp     r0, #REM_TYPE_GHOST
    bne     finish_ability_event
    mov     r0, #REM_EVAR_FLAT
    mov     r1, #1
    bl      WRITE_EVENT_FIELD
    b       finish_ability_event
2:
    bl      attacker_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #REM_EVAR_FLAT
    mov     r1, #1
    bl      WRITE_EVENT_FIELD
    b       finish_ability_event
