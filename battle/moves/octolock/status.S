/* Event field 18 holds the move ID. Ignore other moves before reading the
 * target for this event.
 */
check_octolock_move_id:
    mov r0,#18
    bl READ_EVENT_FIELD
    cmp r0,r7
    bne PATCH_FINISH_MOVE_EVENT
    mov r0,#6
    b BATTLE_TARGET_116F50
