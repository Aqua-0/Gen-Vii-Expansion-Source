/* Walk the event target list by count and queue one item removal per target.
 */
effect_corrosive_gas:
    cmp     r6, #FINAL_EVENT_UNCATEGORIZE
    bne     finish_move_event
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, #FINAL_EVAR_TARGET_COUNT
    bl      READ_EVENT_FIELD
    mov     r9, r0
    mov     r10, #0
1:
    cmp     r10, r9
    bhs     finish_move_event
    add     r0, r10, #FINAL_EVAR_TARGET1
    bl      READ_EVENT_FIELD
    mov     r2, r0
    mov     r0, r5
    mov     r1, r8
    bl      effect_push_remove_item
    add     r10, r10, #1
    b       1b
