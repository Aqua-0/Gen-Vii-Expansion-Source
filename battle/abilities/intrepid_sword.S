/* Record the first activation on the battler so a new switch-in factor cannot
 * grant a second Attack boost.
 */
/* ------------------------------------------------------------------------- */
/* Sword/Shield Ability behavior.                                            */

expanded_ability_intrepid_sword:
    cmp     r6, #REM_EVENT_MEMBER_IN
    bne     finish_ability_event
    bl      event_battler_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    mov     r2, #REM_PERM_INTREPID_USED
    bl      expanded_ability_once_per_battle_try_set
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    mov     r3, #1
    bl      queue_stat_change
    b       finish_ability_event
