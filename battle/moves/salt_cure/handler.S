effect_salt_cure:
    cmp     r6, #FINAL_EVENT_DAMAGE_END_HIT
    bne     finish_move_event
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    /* Register the residual state on the resolved defender.  A factor's
     * owner ID is fixed when event registration links it into the event system;
     * rewriting the original attacker's owner ID cannot migrate ownership. */
    mov     r0, #FINAL_EVAR_DEF
    bl      READ_EVENT_FIELD
    mov     r1, r4
    bl      effect_add_salt_cure_state
    b       finish_move_event

/* Target-owned persistent state.  GetKeyTiming The retail timing lookup cleanup removes this factor
 * when its dependent battler leaves, while switching the original user has
 * no effect.  It deliberately does not use WAZASICK_BIND, so there is no
 * trapping, finite bind timer, or Binding Band/Grip Claw interaction. */
effect_salt_cure_state:
    cmp     r6, #FINAL_EVENT_TURN_END
    bne     finish_move_event
    mov     r9, r8
    mov     r0, r5
    mov     r1, r9
    bl      FIND_OCCUPIED_POSITION
    cmp     r0, #4
    bhs     finish_move_event
    mov     r0, r5
    mov     r1, r9
    bl      LOOK_UP_BATTLER
    mov     r10, r0
    bl      IS_FAINTED
    cmp     r0, #0
    bne     finish_move_event
    mov     r0, r10
    bl      READ_BATTLER_TYPE
    mov     r11, r0
    mov     r0, r10
    mov     r1, #8
    bl      DIVIDE_MAX_HP
    mov     r10, r0
    and     r0, r11, #0x1f
    mov     r1, r11, lsr #5
    and     r1, r1, #0x1f
    cmp     r0, #FINAL_TYPE_WATER
    cmpne   r1, #FINAL_TYPE_WATER
    beq     3f
    cmp     r0, #FINAL_TYPE_STEEL
    cmpne   r1, #FINAL_TYPE_STEEL
    bne     4f
3:
    /* Use floor(maxHP/4), not 2*floor(maxHP/8). */
    mov     r0, r5
    mov     r1, r9
    bl      LOOK_UP_BATTLER
    mov     r1, #4
    bl      DIVIDE_MAX_HP
    mov     r10, r0
4:
    mov     r0, r5
    mov     r1, r9
    mov     r2, r9
    mov     r3, r10
    bl      effect_push_salt_cure_damage
    b       finish_move_event
