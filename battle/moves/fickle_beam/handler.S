/* A roll below 30 doubles the attacker's move power. Other rolls leave the
 * existing ratio intact.
 */
damage_move_fickle_beam:
    cmp     r6, #EVENT_WAZA_POWER
    bne     finish_damage_move_event
    mov     r0, #EVAR_POKEID_ATK
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_damage_move_event
    mov     r0, #100
    bl      ROLL_BELOW
    cmp     r0, #30
    bhs     finish_damage_move_event
    bl      double_move_power
    b       finish_damage_move_event
