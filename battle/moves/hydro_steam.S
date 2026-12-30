field_move_hydro_steam:
    cmp     r6, #EVENT_WAZA_POWER
    bne     finish_field_move_event
    mov     r0, #EVAR_POKEID_ATK
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_field_move_event
    mov     r0, r5
    bl      move_weather_r8
    bl      IS_SUNLIGHT
    cmp     r0, #0
    beq     finish_field_move_event
    mov     r0, #EVAR_WAZA_POWER_RATIO
    mov     r1, #0x3000           /* 3.0x cancels 0.5x and yields 1.5x */
    bl      SCALE_EVENT_FIELD
    b       finish_field_move_event
