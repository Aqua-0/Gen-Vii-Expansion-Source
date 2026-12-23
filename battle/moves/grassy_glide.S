/* Add one to the user's current priority when grounded on Grassy Terrain. Reading the
 * current value preserves earlier priority adjustments.
 */
field_move_grassy_glide:
    cmp     r6, #EVENT_GET_WAZA_PRI
    bne     finish_field_move_event
    mov     r0, #EVAR_POKEID_ATK
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_field_move_event
    mov     r0, r5
    bl      field_move_user_terrain
    cmp     r0, #GROUND_GRASS
    bne     finish_field_move_event
    mov     r0, #EVAR_WAZA_PRI
    bl      READ_EVENT_FIELD
    add     r1, r0, #1
    mov     r0, #EVAR_WAZA_PRI
    bl      WRITE_EVENT_FIELD
    b       finish_field_move_event
