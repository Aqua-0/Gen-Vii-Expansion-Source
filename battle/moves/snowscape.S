/* Use the existing hail effect for this field event and finish without
 * continuing the move callback.
 */
field_move_snowscape:
    cmp     r6, #EVENT_FIELD_EFFECT_CALL
    bne     finish_field_move_event
    bl      field_move_push_hail
    b       finish_field_move_event
