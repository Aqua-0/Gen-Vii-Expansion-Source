/* Check eligibility before execution. Only remove Electric typing after a
 * successful hit.
 */
effect_double_shock:
    cmp     r6, #FINAL_EVENT_EXEC_CHECK3
    beq     1f
    cmp     r6, #FINAL_EVENT_DAMAGE_END_HIT_L1
    bne     finish_move_event
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, r5
    mov     r1, r8
    bl      LOOK_UP_BATTLER
    bl      READ_BATTLER_TYPE
    mov     r10, r0
    and     r1, r10, #0x1f
    mov     r2, r10, lsr #5
    and     r2, r2, #0x1f
    cmp     r1, #FINAL_TYPE_ELECTRIC
    bne     2f
    cmp     r2, #FINAL_TYPE_ELECTRIC
    beq     3f
    mov     r1, r2
    b       4f
2:
    cmp     r2, #FINAL_TYPE_ELECTRIC
    bne     finish_move_event
4:
    orr     r10, r1, r1, lsl #5
    orr     r10, r10, #(FINAL_TYPE_NULL << 10)
    b       5f
3:
    ldr     r10, =0x4a52
5:
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    mov     r3, r10
    bl      effect_push_type
    b       finish_move_event
1:
    bl      event_battler_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, r5
    mov     r1, r8
    bl      LOOK_UP_BATTLER
    bl      READ_BATTLER_TYPE
    and     r1, r0, #0x1f
    mov     r2, r0, lsr #5
    and     r2, r2, #0x1f
    cmp     r1, #FINAL_TYPE_ELECTRIC
    cmpne   r2, #FINAL_TYPE_ELECTRIC
    beq     finish_move_event
    bl      effect_set_fail
    b       finish_move_event
