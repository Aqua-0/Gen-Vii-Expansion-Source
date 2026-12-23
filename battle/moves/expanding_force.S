/* Use the attacker's grounded terrain for both the targeting change and the
 * power bonus.
 */
field_move_expanding_force:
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
    cmp     r0, #GROUND_PSYCHIC
    bne     finish_field_move_event
    bl      field_move_mul_1_5
    b       finish_field_move_event
1:
    mov     r0, #EVAR_POKEID
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_field_move_event
    mov     r0, r5
    mov     r1, r8
    bl      field_move_ground_if_grounded
    cmp     r0, #GROUND_PSYCHIC
    bne     finish_field_move_event
    mov     r0, #EVAR_TARGET_TYPE
    mov     r1, #TARGET_ENEMY_ALL
    bl      WRITE_EVENT_FIELD
    b       finish_field_move_event
