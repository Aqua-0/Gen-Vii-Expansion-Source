/* The user's grounded terrain determines both the type override and the power
 * multiplier.
 */
field_move_terrain_pulse:
    cmp     r6, #EVENT_WAZA_PARAM
    beq     1f
    cmp     r6, #EVENT_WAZA_POWER
    bne     finish_field_move_event
    mov     r0, #EVAR_POKEID_ATK
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_field_move_event
    mov     r0, r5
    mov     r1, r8
    bl      field_move_ground_if_grounded
    cmp     r0, #GROUND_GRASS
    blo     finish_field_move_event
    cmp     r0, #GROUND_PSYCHIC
    bhi     finish_field_move_event
    bl      field_move_mul_2
    b       finish_field_move_event
1:
    mov     r0, #EVAR_POKEID
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_field_move_event
    mov     r0, r5
    mov     r1, r8
    bl      field_move_ground_if_grounded
    cmp     r0, #GROUND_GRASS
    moveq   r1, #TYPE_GRASS
    beq     2f
    cmp     r0, #GROUND_MIST
    moveq   r1, #TYPE_FAIRY
    beq     2f
    cmp     r0, #GROUND_ELECTRIC
    moveq   r1, #TYPE_ELECTRIC
    beq     2f
    cmp     r0, #GROUND_PSYCHIC
    moveq   r1, #TYPE_PSYCHIC
    bne     finish_field_move_event
2:
    mov     r0, #EVAR_WAZA_TYPE
    bl      WRITE_EVENT_FIELD
    b       finish_field_move_event
