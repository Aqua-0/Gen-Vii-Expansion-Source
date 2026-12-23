/* Keep the initial Speed drop separate from the later Fire power check against
 * the marked target.
 */
effect_tar_shot:
    cmp     r6, #FINAL_EVENT_UNCATEGORIZE
    beq     1f
    cmp     r6, #FINAL_EVENT_WAZA_POWER
    bne     effect_tar_validate
    ldr     r9, [r4, #0x20]
    cmp     r9, #0
    beq     finish_move_event
    mov     r0, #FINAL_EVAR_DEF
    bl      READ_EVENT_FIELD
    ldr     r1, [r4, #0x1c]
    cmp     r0, r1
    bne     finish_move_event
    mov     r0, #FINAL_EVAR_WAZA_TYPE
    bl      READ_EVENT_FIELD
    cmp     r0, #FINAL_TYPE_FIRE
    bne     finish_move_event
    mov     r0, #EVAR_WAZA_POWER_RATIO
    mov     r1, #0x2000
    bl      SCALE_EVENT_FIELD
    b       finish_move_event
1:
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, #FINAL_EVAR_TARGET1
    bl      READ_EVENT_FIELD
    mov     r9, r0
    str     r0, [r4, #0x1c]
    mov     r0, #1
    str     r0, [r4, #0x20]
    str     r0, [r4, #0x34]
    mov     r0, r5
    mov     r1, r8
    mov     r2, r9
    mov     r3, #FINAL_BPP_SPEED_RANK
    mvn     r10, #0
    str     r10, [sp]
    bl      queue_stat_change_with_stack_amount
    b       finish_move_event
effect_tar_validate:
    cmp     r6, #FINAL_EVENT_ACTPROC_START
    bne     finish_move_event
    bl      effect_validate_stored_target
    b       finish_move_event
