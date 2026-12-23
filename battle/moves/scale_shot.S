field_move_scale_shot:
    /*
     * Gen VII applies ordinary user-rank record effects once per hit.  Mark
     * them here instead: DAMAGEPROC_END_HIT_L1 is called once after the
     * complete multi-hit damage loop and only when at least one hit landed.
     */
    cmp     r6, #EVENT_DAMAGEPROC_END_HIT_L1
    bne     finish_field_move_event
    mov     r0, #EVAR_POKEID_ATK
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_field_move_event
    bl      field_move_push_scale_shot_ranks
    b       finish_field_move_event
