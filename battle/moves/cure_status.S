/* Check the event attacker against the move user before handing the target
 * list to the cure helper.
 */
damage_move_cure_status:
    cmp     r6, #EVENT_UNCATEGORIZE_WAZA
    bne     finish_damage_move_event
    mov     r0, #EVAR_POKEID_ATK
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_damage_move_event
    bl      damage_move_push_target_cure
    b       finish_damage_move_event
