/* Apply the 1.5 multiplier only when the user's grounded terrain check returns
 * Misty Terrain.
 */
field_move_misty_explosion:
    cmp     r6, #EVENT_WAZA_POWER
    bne     field_move_allow
    mov     r0, #EVAR_POKEID_ATK
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     field_move_allow
    mov     r0, r5
    mov     r1, r8
    bl      field_move_ground_if_grounded
    cmp     r0, #GROUND_MIST
    bne     field_move_allow
    bl      field_move_mul_1_5
    b       field_move_allow
