/* Check the defender's action flag. Double power only while that battler has
 * yet to act.
 */
damage_move_first_action_power:
    cmp     r6, #EVENT_WAZA_POWER
    bne     finish_damage_move_event
    mov     r0, #EVAR_POKEID_ATK
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_damage_move_event
    mov     r0, #EVAR_POKEID_DEF
    bl      READ_EVENT_FIELD
    mov     r1, r0
    mov     r0, r5
    bl      LOOK_UP_BATTLER
    ldrb    r0, [r0, #BTL_POKEPARAM_TURNFLAG_OFFSET]
    tst     r0, #TURNFLG_ACTION_DONE_MASK
    bne     finish_damage_move_event
    bl      double_move_power
    b       finish_damage_move_event
