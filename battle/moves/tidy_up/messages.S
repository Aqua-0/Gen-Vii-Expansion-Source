/* Scan active battlers for substitutes separately from side effects so both
 * kinds of cleanup can run.
 */
unified_effect_tidy_up:
    cmp     r6, #FINAL_EVENT_UNCATEGORIZE
    bne     finish_move_event
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, r5
    mov     r1, #FINAL_HANDEX_SIDE_REMOVE
    mov     r2, r8
    bl      BEGIN_BATTLE_EFFECT
    mov     r9, r0
    mov     r0, #0xc0
    strb    r0, [r9, #4]
    mov     r0, #0x41
    strb    r0, [r9, #5]
    mov     r0, #0
    strb    r0, [r9, #6]
    strb    r0, [r9, #7]
    mov     r0, #5                  
    strb    r0, [r9, #8]
    mov     r0, r5
    mov     r1, r9
    bl      COMMIT_BATTLE_EFFECT
    mov     r9, #0
1:
    cmp     r9, #24
    bhs     2f
    mov     r0, r5
    mov     r1, r9
    bl      find_active_battler
    cmp     r0, #0
    beq     3f
    mov     r10, r0
    bl      HAS_SUBSTITUTE
    cmp     r0, #0
    movne   r0, r10
    blne    REMOVE_SUBSTITUTE
3:
    add     r9, r9, #1
    b       1b
2:
    mov r0,r5
    ldr r1,=MSG_tidy
    mov r2,r8
    mov r3,#0
    mov ip,#0
    bl unified_queue_message
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    mov     r3, #1
    bl      queue_stat_change
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    mov     r3, #5
    bl      queue_stat_change
    b       finish_move_event


.ltorg
