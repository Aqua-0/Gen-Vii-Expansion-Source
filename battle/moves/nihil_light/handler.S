/* Split the defense event from the type check. Inspect the target's types only
 * when the current affinity is zero.
 */
effect_nihil_light:
    cmp     r6, #FINAL_EVENT_DEF_GUARD
    beq     effect_nihil_guard
    cmp     r6, #FINAL_EVENT_REWRITE_AFFINITY
    bne     finish_move_event
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, #FINAL_EVAR_TYPE_AFFINITY
    bl      READ_EVENT_FIELD
    cmp     r0, #0
    bne     finish_move_event
    mov     r0, #FINAL_EVAR_DEF
    bl      READ_EVENT_FIELD
    mov     r1, r0
    mov     r0, r5
    bl      LOOK_UP_BATTLER
    bl      READ_BATTLER_TYPE
    and     r1, r0, #0x1f
    mov     r2, r0, lsr #5
    and     r2, r2, #0x1f
    cmp     r1, #FINAL_TYPE_DRAGON
    cmpne   r2, #FINAL_TYPE_DRAGON
    bne     finish_move_event
    mov     r0, #FINAL_EVAR_TYPE_AFFINITY
    mov     r1, #7
    bl      WRITE_EVENT_FIELD
    b       finish_move_event
effect_nihil_guard:
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, #FINAL_EVAR_GEN_FLAG
    mov     r1, #1
    bl      WRITE_EVENT_FIELD
    b       finish_move_event
effect_mid_pool_3:
    .ltorg
