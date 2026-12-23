/* Claim the once-per-battle flag before queuing Defense. Switching in again
 * must not grant a second boost.
 */
expanded_ability_dauntless_shield:
    cmp     r6, #REM_EVENT_MEMBER_IN
    bne     finish_ability_event
    bl      event_battler_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    mov     r2, #REM_PERM_DAUNTLESS_USED
    bl      expanded_ability_once_per_battle_try_set
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    mov     r3, #2
    bl      queue_stat_change
    b       finish_ability_event
