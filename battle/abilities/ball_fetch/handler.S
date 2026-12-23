/*
 * Poké Ball use is outside the ordinary move sequence.  Capture-success ends
 * the battle, so restoring the remembered first ball at turn end naturally
 * limits Ball Fetch to failed throws.
 */
expanded_ability_ball_fetch:
    cmp     r6, #REM_EVENT_USE_ITEM
    beq     1f
    cmp     r6, #REM_EVENT_USE_ITEM_TMP
    beq     1f
    cmp     r6, #REM_EVENT_TURN_END
    bne     finish_ability_event
    ldr     r9, [r4, #0x20]
    cmp     r9, #0
    beq     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    bl      LOOK_UP_BATTLER
    ldrh    r0, [r0, #FINAL_BPP_ITEM]
    cmp     r0, #0
    bne     2f
    mov     r0, r5
    mov     r1, r8
    mov     r2, #REM_PERM_BALL_FETCH_USED
    bl      expanded_ability_once_per_battle_try_set
    cmp     r0, #0
    beq     2f
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    mov     r3, r9
    bl      expanded_ability_push_set_item
    mov     r0, #0
    str     r0, [r4, #0x20]
    mov     r0, #1
    str     r0, [r4, #0x1c]
    b       finish_ability_event
2:
    mov     r0, #0
    str     r0, [r4, #0x20]
    b       finish_ability_event
1:
    ldr     r0, [r4, #0x1c]
    cmp     r0, #0
    bne     finish_ability_event
    ldr     r0, [r4, #0x20]
    cmp     r0, #0
    bne     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    mov     r2, #REM_PERM_BALL_FETCH_USED
    bl      expanded_ability_once_per_battle_is_set
    cmp     r0, #0
    bne     finish_ability_event
    mov     r0, #REM_EVAR_ITEM
    bl      READ_EVENT_FIELD
    mov     r9, r0
    bl      expanded_ability_is_ball_item
    cmp     r0, #0
    strne   r9, [r4, #0x20]
    b       finish_ability_event
