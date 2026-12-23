/* Resolve the target's held item before queuing the reveal message. The empty
 * slot takes the failure path.
 */
unified_effect_poltergeist:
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
    beq 91f
    mov r10,r0
    mov r0,#FINAL_EVAR_TARGET1
    bl READ_EVENT_FIELD
    mov r9,r0
    mov r0,r5
    ldr r1,=MSG_poltergeist
    mov r2,r9
    mov r3,r10
    mov ip,#0
    bl unified_queue_message
    b finish_move_event
91:
    bl      effect_set_fail
    b       finish_move_event


.ltorg
