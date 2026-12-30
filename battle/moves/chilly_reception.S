/* Queue hail and return through the allow path so the remaining move
 * processing can switch the user out.
 */
field_move_chilly_reception:
    cmp     r6, #EVENT_FIELD_EFFECT_CALL
    bne     field_move_allow
    bl      chilly_reception_notice
    b       field_move_allow
