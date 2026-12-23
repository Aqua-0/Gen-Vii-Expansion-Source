damage_move_post_hit_hazard:
    cmp     r6, #EVENT_DAMAGEPROC_END_HIT_L1
    bne     finish_damage_move_event
    mov     r0, #EVAR_POKEID_ATK
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_damage_move_event
    mov     r0, #2                  /* remap the donor's native event */
    b       damage_move_dispatch_done
