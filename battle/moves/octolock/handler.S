/* Keep the target ID across turns. Revalidate it before applying the recurring
 * stat drops.
 */
effect_octolock:
    cmp     r6, #FINAL_EVENT_UNCATEGORIZE
    beq     1f
    cmp     r6, #FINAL_EVENT_TURN_END
    beq     2f
    cmp     r6, #FINAL_EVENT_ACTPROC_START
    bne     finish_move_event
    bl      effect_validate_stored_target
    b       finish_move_event
1:
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, #FINAL_EVAR_TARGET1
    bl      READ_EVENT_FIELD
    str     r0, [r4, #0x1c]
    mov     r9, r0
    mov     r0, #1
    str     r0, [r4, #0x20]
    str     r0, [r4, #0x34]
    mov     r0, r5
    mov     r1, r8
    mov     r2, r9
    mov     r3, r8
    bl      effect_push_trap
    b       finish_move_event
2:
    ldr     r0, [r4, #0x20]
    cmp     r0, #0
    beq     finish_move_event
    bl      effect_validate_stored_target
    ldr     r0, [r4, #0x20]
    cmp     r0, #0
    beq     finish_move_event
    ldr     r10, [r4, #0x1c]
    mov     r0, r5
    mov     r1, r8
    mov     r2, r10
    mov     r3, #2
    mvn     r9, #0
    str     r9, [sp]
    bl      queue_stat_change_with_stack_amount
    mov     r0, r5
    mov     r1, r8
    mov     r2, r10
    mov     r3, #4
    mvn     r9, #0
    str     r9, [sp]
    bl      queue_stat_change_with_stack_amount
    b       finish_move_event
