/* Queue the message on the same successful roll that doubles power so the two
 * results agree.
 */
turn_damage_move_fickle_beam:
    cmp     r6, #EVENT_WAZA_POWER
    bne     finish_damage_move_event
    mov     r0, #EVAR_POKEID_ATK
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_damage_move_event
    mov     r0, #100
    bl      ROLL_BELOW
    cmp     r0, #30
    bhs     finish_damage_move_event
    bl      double_move_power
    mov r0,r5
    ldr r1,=MSG_FICKLE
    mov r2,r8
    mov r3,#0
    mov ip,#0
    bl unified_queue_message
    b       finish_damage_move_event

.ltorg
