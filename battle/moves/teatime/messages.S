/* Only battlers holding berries enter the activation path. The scan covers
 * both sides.
 */
unified_effect_teatime:
    cmp     r6, #FINAL_EVENT_EXEC_CHECK3
    beq     1f
    cmp     r6, #FINAL_EVENT_UNCATEGORIZE
    bne     finish_move_event
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r9, #0
2:
    mov     r0, r5
    mov     r1, r9
    bl      find_active_battler
    cmp     r0, #0
    beq     3f
    ldrh    r10, [r0, #FINAL_BPP_ITEM]
    mov     r0, r10
    bl      effect_is_berry
    cmp     r0, #0
    beq     3f
    mov     r0, r5
    mov     r1, r8
    mov     r2, r9
    mov     r3, r10
    bl      effect_consume_and_activate_berry
3:
    add     r9, r9, #1
    cmp     r9, #24
    blo     2b
    mov r0,r5
    ldr r1,=MSG_tea
    mov r2,r8
    mov r3,#0
    mov ip,#0
    bl unified_queue_message
    b       finish_move_event
1:
    bl      event_battler_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    bl      effect_any_active_berry
    cmp     r0, #0
    bne     finish_move_event
    bl      effect_set_fail
    b       finish_move_event


.ltorg
