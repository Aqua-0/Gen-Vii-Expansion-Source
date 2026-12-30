field_move_charge_move:
    cmp     r6, #EVENT_CHECK_TAMETURN_SKIP
    beq     1f
    cmp     r6, #EVENT_WAZA_POWER
    beq     finish_field_move_event         /* never inherit Solar Beam's penalty */
    cmp     r6, #EVENT_TAME_START_FIXED
    beq     2f
    b       charge_move_notice
1:
    mov     r0, #EVAR_POKEID_ATK
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_field_move_event
    ldr     ip, =905
    cmp     r7, ip
    bne     finish_field_move_event         /* Meteor Beam never skips in sun */
    mov     r0, r5
    bl      move_weather_r8
    bl      IS_RAIN
    cmp     r0, #0
    beq     finish_field_move_event
    mov     r0, #EVAR_GEN_FLAG
    mov     r1, #1
    bl      WRITE_EVENT_FIELD
    b       finish_field_move_event
2:
    bl      field_move_push_spatk
    b       finish_field_move_event
