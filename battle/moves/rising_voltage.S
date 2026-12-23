/* Test terrain under the defender. The helper excludes airborne targets before
 * the power multiplier is applied.
 */
field_move_rising_voltage:
    cmp     r6, #EVENT_WAZA_POWER
    bne     finish_field_move_event
    mov     r0, #EVAR_POKEID_ATK
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_field_move_event
    mov     r0, #EVAR_POKEID_DEF
    bl      READ_EVENT_FIELD
    mov     r1, r0
    mov     r0, r5
    bl      field_move_ground_if_grounded
    cmp     r0, #GROUND_ELECTRIC
    bne     finish_field_move_event
    bl      field_move_mul_2
    b       finish_field_move_event
