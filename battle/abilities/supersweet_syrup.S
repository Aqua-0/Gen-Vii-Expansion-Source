/* Claim the activation flag before scanning targets. All active opponents
 * share the same activation.
 */
expanded_ability_supersweet_syrup:
    cmp     r6, #REM_EVENT_MEMBER_IN
    beq     1f
    cmp     r6, #REM_EVENT_CHANGE_ABILITY_AFTER
    bne     finish_ability_event
1:
    bl      event_battler_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    mov     r2, #REM_PERM_SUPERSWEET_USED
    bl      expanded_ability_once_per_battle_try_set
    cmp     r0, #0
    beq     finish_ability_event
    mov     r9, #0
2:
    cmp     r9, #24
    bhs     finish_ability_event
    mov     r0, r5
    mov     r1, r9
    bl      find_active_battler
    cmp     r0, #0
    beq     3f
    ldr     r0, [r5, #4]
    mov     r1, r8
    mov     r2, r9
    bl      ARE_ALLIES
    cmp     r0, #0
    bne     3f
    mov     r0, r5
    mov     r1, r8
    mov     r2, r9
    mov     r3, #7
    mvn     r10, #0
    str     r10, [sp]
    bl      queue_stat_change_with_stack_amount
3:
    add     r9, r9, #1
    b       2b
