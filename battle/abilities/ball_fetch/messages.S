/* The message and item grant share the saved ball ID. Check the once-per-
 * battle flag before returning the ball at turn end.
 */
unified_fetch_item:
    push    {r4, r5, r6, r7, r8, r9, lr}
    sub     sp, sp, #4
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    mov     r0, r4
    mov     r1, #FINAL_HANDEX_SET_ITEM
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r1, r0
    strh    r7, [r1, #4]
    mov     r0, #0
    strb    r6, [r1, #6]
    strb    r0, [r1, #7]
    strb    r0, [r1, #8]
    strb    r0, [r1, #9]
    strb    r0, [r1, #10]
    mov r8,r1
    add r0,r8,#12
    ldr r1,=MSG_fetch
    mov r2,r6
    mov r3,r7
    mov ip,#0
    bl unified_init_message
    mov r1,r8
    mov     r0, r4
    bl      COMMIT_BATTLE_EFFECT
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, r8, r9, pc}



.ltorg

unified_expanded_ability_ball_fetch:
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
    bl      unified_fetch_item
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


.ltorg
