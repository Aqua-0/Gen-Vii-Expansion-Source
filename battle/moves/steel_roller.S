field_move_steel_roller:
    cmp     r6, #EVENT_WAZA_EXECUTE_CHECK_3RD
    bne     field_move_allow
    mov     r0, #EVAR_POKEID
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     field_move_allow
    mov     r0, r5
    mov     r1, #10                 /* terrain */
    bl      FIELD_EFFECT_ACTIVE
    cmp     r0, #0
    bne     field_move_allow
    mov     r0, #EVAR_FAIL_CAUSE
    mov     r1, #FAIL_CAUSE_OTHER
    bl      WRITE_EVENT_FIELD
    b       field_move_allow
