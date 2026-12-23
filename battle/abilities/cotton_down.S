/* Scan all 24 battler IDs after a direct hit. Skip the holder and empty
 * positions, but include active allies. Stat 5 is Speed and the stacked
 * amount is -1.
 */
expanded_ability_cotton_down:
    cmp     r6, #REM_EVENT_WAZA_DMG_REACTION
    bne     finish_ability_event
    bl      expanded_ability_real_hit_on_owner
    cmp     r0, #0
    beq     finish_ability_event
    mov     r9, #0
1:
    cmp     r9, #24
    bhs     finish_ability_event
    cmp     r9, r8
    beq     2f
    mov     r0, r5
    mov     r1, r9
    bl      find_active_battler
    cmp     r0, #0
    beq     2f
    mov     r0, r5
    mov     r1, r8
    mov     r2, r9
    mov     r3, #5
    mvn     r10, #0
    str     r10, [sp]
    bl      queue_stat_change_with_stack_amount
2:
    add     r9, r9, #1
    b       1b
