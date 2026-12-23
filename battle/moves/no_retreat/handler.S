/* Check the reuse restriction before execution. Queue the stat changes and
 * trapping effect only on the execution path.
 */
effect_no_retreat:
    cmp     r6, #FINAL_EVENT_EXEC_CHECK3
    beq     1f
    cmp     r6, #FINAL_EVENT_UNCATEGORIZE
    bne     finish_move_event
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, #1
    str     r0, [r4, #0x1c]
    str     r0, [r4, #0x34]
    mov     r9, #1
2:
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    mov     r3, r9
    bl      queue_stat_change
    add     r9, r9, #1
    cmp     r9, #6
    blo     2b
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    mov     r3, r8
    bl      effect_push_trap
    b       finish_move_event
1:
    bl      event_battler_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, #FINAL_EVAR_WAZAID
    bl      READ_EVENT_FIELD
    ldr     ip, =748
    cmp     r0, ip
    bne     finish_move_event
    ldr     r0, [r4, #0x1c]
    cmp     r0, #0
    beq     finish_move_event
    bl      effect_set_fail
    b       finish_move_event
