/* Fail during execution checks when the selected defender has no held item.
 */
effect_poltergeist:
    cmp     r6, #FINAL_EVENT_EXEC_CHECK3
    bne     finish_move_event
    bl      event_battler_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, #FINAL_EVAR_TARGET1
    bl      READ_EVENT_FIELD
    mov     r1, r0
    mov     r0, r5
    bl      LOOK_UP_BATTLER
    ldrh    r0, [r0, #FINAL_BPP_ITEM]
    cmp     r0, #0
    bne     finish_move_event
    bl      effect_set_fail
    b       finish_move_event
