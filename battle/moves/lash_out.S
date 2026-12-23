/* Check the user's stages at power calculation. A negative stage selects the
 * 0x2000 multiplier for double power.
 */
effect_lash_out:
    cmp     r6, #FINAL_EVENT_WAZA_POWER
    bne     finish_move_event
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, r5
    mov     r1, r8
    bl      LOOK_UP_BATTLER
    bl      effect_any_rank_below
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, #EVAR_WAZA_POWER_RATIO
    mov     r1, #0x2000
    bl      SCALE_EVENT_FIELD
    b       finish_move_event
