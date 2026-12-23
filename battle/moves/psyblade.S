/* Read the field terrain directly. Electric Terrain scales power by 1.5
 * without a separate grounding check.
 */
field_move_psyblade:
    cmp     r6, #EVENT_WAZA_POWER
    bne     finish_field_move_event
    mov     r0, #EVAR_POKEID_ATK
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_field_move_event
    mov     r0, r5
    bl      READ_TERRAIN
    cmp     r0, #GROUND_ELECTRIC
    bne     finish_field_move_event
    bl      field_move_mul_1_5
    b       finish_field_move_event
