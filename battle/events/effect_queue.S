/* r0=flow, r1=cause user, r2=target, r3=rank type; +1. */
queue_stat_change:
    push    {r4, r5, r6, r7, lr}
    sub     sp, sp, #4
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    mov     r0, r4
    mov     r1, #FINAL_HANDEX_RANK
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r1, r0
    strb    r7, [r1, #4]
    strb    r6, [r1, #12]
    mov     r0, #1
    strb    r0, [r1, #16]
    strb    r0, [r1, #17]
    mov     r0, #6
    strb    r0, [r1, #18]
    mov     r0, r4
    bl      COMMIT_BATTLE_EFFECT
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, pc}

/*
 * r0=flow, r1=cause user, r2=target, r3=rank type, entry [sp]=signed volume.
 */
queue_stat_change_with_stack_amount:
    ldr     ip, [sp]
    push    {r4, r5, r6, r7, r8, lr}
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    mov     r8, ip
    mov     r0, r4
    mov     r1, #FINAL_HANDEX_RANK
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r1, r0
    strb    r7, [r1, #4]
    strb    r6, [r1, #12]
    mov     r0, #1
    strb    r0, [r1, #16]
    strb    r8, [r1, #17]
    mov     r0, #6
    strb    r0, [r1, #18]
    mov     r0, r4
    bl      COMMIT_BATTLE_EFFECT
    pop     {r4, r5, r6, r7, r8, pc}

/* r0=flow, r1=cause user, r2=target, r3=sick. */
queue_persistent_status:
    push    {r4, r5, r6, r7, lr}
    sub     sp, sp, #4
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    mov     r0, r4
    mov     r1, #FINAL_HANDEX_ADD_SICK
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r1, r0
    strh    r7, [r1, #4]
    mov     r0, r5, lsl #3
    cmp     r7, #FINAL_SICK_SLEEP
    cmpne   r7, #FINAL_SICK_CONFUSION
    orreq   r0, r0, #2
    orreq   r0, r0, #0x300         /* fixed three-turn condition */
    orrne   r0, r0, #1             /* permanent major condition */
    str     r0, [r1, #8]
    mov     r0, #0
    str     r0, [r1, #12]
    strb    r0, [r1, #16]
    mov     r0, #1
    strb    r0, [r1, #17]
    mov     r0, #0
    strb    r0, [r1, #18]
    strb    r0, [r1, #19]
    strb    r6, [r1, #20]
    strb    r0, [r1, #21]
    mov     r0, r4
    bl      COMMIT_BATTLE_EFFECT
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, pc}

/*
 * r0=flow, r1=cause user, r2=target, r3=dependency poke.
 * Trap duration ends with the dependency leaving the field.
 */
effect_push_trap:
    push    {r4, r5, r6, r7, lr}
    sub     sp, sp, #4
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    mov     r0, r4
    mov     r1, #FINAL_HANDEX_ADD_SICK
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r1, r0
    mov     r0, #FINAL_SICK_TRAP
    strh    r0, [r1, #4]
    mov     r0, r5, lsl #3
    orr     r0, r0, r7, lsl #8
    orr     r0, r0, #3
    str     r0, [r1, #8]
    mov     r0, #0
    str     r0, [r1, #12]
    strb    r0, [r1, #16]
    mov     r0, #1
    strb    r0, [r1, #17]
    mov     r0, #0
    strb    r0, [r1, #18]
    strb    r0, [r1, #19]
    strb    r6, [r1, #20]
    strb    r0, [r1, #21]
    mov     r0, r4
    bl      COMMIT_BATTLE_EFFECT
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, pc}

/* r0=flow, r1=cause user, r2=target, r3=signed volume. */
queue_hp_change:
    push    {r4, r5, r6, r7, lr}
    sub     sp, sp, #4
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    mov     r0, r4
    mov     r1, #FINAL_HANDEX_SHIFT_HP
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r1, r0
    ldr     r0, [r1]
    orr     r0, r0, #0x800000
    str     r0, [r1]
    mov     r0, #1
    strb    r0, [r1, #4]
    mov     r0, #0
    strb    r0, [r1, #5]
    strb    r0, [r1, #6]
    strb    r6, [r1, #7]
    str     r7, [r1, #12]
    str     r0, [r1, #28]
    mov     r0, r4
    bl      COMMIT_BATTLE_EFFECT
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, pc}

/* r0=flow, r1=cause user, r2=target, r3=positive damage. */
queue_damage:
    push    {r4, r5, r6, r7, lr}
    sub     sp, sp, #4
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    mov     r0, r4
    mov     r1, #FINAL_HANDEX_DAMAGE
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r1, r0
    mov     r0, #0
    strh    r7, [r1, #4]
    strb    r6, [r1, #6]
    strb    r0, [r1, #7]
    strh    r0, [r1, #8]
    strb    r0, [r1, #10]
    strb    r0, [r1, #11]
    str     r0, [r1, #12]
    mov     r0, r4
    bl      COMMIT_BATTLE_EFFECT
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, pc}

/* Native residual-style damage command with the stock dynamic move-name text. */
effect_push_salt_cure_damage:
    push    {r4, r5, r6, r7, r8, lr}
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    mov     r0, r4
    mov     r1, #FINAL_HANDEX_DAMAGE
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r8, r0
    mov     r0, #0
    strh    r7, [r8, #4]
    strb    r6, [r8, #6]
    strb    r0, [r8, #7]
    strh    r0, [r8, #8]
    strb    r0, [r8, #10]
    strb    r0, [r8, #11]
    add     r0, r8, #12
    mov     r1, #FINAL_BTL_STRTYPE_SET
    ldr     r2, =FINAL_STRID_BIND_DAMAGE
    bl      SET_EFFECT_MESSAGE
    add     r0, r8, #12
    mov     r1, r6
    bl      APPEND_EFFECT_MESSAGE_ARG
    add     r0, r8, #12
    ldr     r1, =FINAL_MOVE_SALT_CURE
    bl      APPEND_EFFECT_MESSAGE_ARG
    mov     r0, r4
    mov     r1, r8
    bl      COMMIT_BATTLE_EFFECT
    pop     {r4, r5, r6, r7, r8, pc}

/* r0=resolved defender, r1=the attacking Salt Cure factor.
 * Install at most one reserved Salt Cure state factor per defender.  Walking
 * from the current factor to the list head avoids depending on private event
 * globals and lets a later Salt Cure application refresh as a no-op. */
effect_add_salt_cure_state:
    push    {r4, r5, r6, r7, r8, lr}
    mov     r4, r0
    mov     r5, r1
    mov     r6, r5
1:
    ldr     r0, [r6, #0]
    cmp     r0, #0
    movne   r6, r0
    bne     1b
2:
    ldrb    r0, [r6, #0x10]
    cmp     r0, #FINAL_FACTOR_MOVE
    bne     3f
    ldrh    r0, [r6, #0x38]
    ldr     r1, =FINAL_FACTOR_SALT_CURE_STATE
    cmp     r0, r1
    bne     3f
    ldrb    r0, [r6, #0x3a]
    cmp     r0, r4
    beq     5f
3:
    ldr     r6, [r6, #4]
    cmp     r6, #0
    bne     2b

    sub     sp, sp, #16
    str     r4, [sp, #0]
    ldr     r0, [r5, #8]
    str     r0, [sp, #4]
    ldr     r0, [r5, #0x18]
    mov     r0, r0, lsr #16
    and     r0, r0, #0xff
    str     r0, [sp, #8]
    mov     r0, #0
    str     r0, [sp, #12]
    ldr     r3, [r5, #0x14]
    bic     r3, r3, #0xff000000
    mov     r2, #0              /* BTL_EVPRI_WAZA_DEFAULT */
    ldr     r1, =FINAL_FACTOR_SALT_CURE_STATE
    mov     r0, #FINAL_FACTOR_MOVE
    bl      REGISTER_BATTLE_FACTOR
    add     sp, sp, #16
5:
    pop     {r4, r5, r6, r7, r8, pc}

/* r0=flow, r1=cause user, r2=target. */
effect_push_remove_item:
    push    {r4, r5, r6, lr}
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r0, r4
    mov     r1, #FINAL_HANDEX_SET_ITEM
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r1, r0
    mov     r0, #0
    strh    r0, [r1, #4]
    strb    r6, [r1, #6]
    strb    r0, [r1, #7]
    strb    r0, [r1, #8]
    strb    r0, [r1, #9]
    strb    r0, [r1, #10]
    mov     r0, r4
    bl      COMMIT_BATTLE_EFFECT
    pop     {r4, r5, r6, pc}

/* r0=flow, r1=cause user, r2=target, r3=ability. */
effect_push_ability:
    push    {r4, r5, r6, r7, lr}
    sub     sp, sp, #4
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    mov     r0, r4
    mov     r1, #FINAL_HANDEX_CHANGE_ABILITY
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r1, r0
    mov     r0, #0
    strb    r0, [r1, #4]
    strh    r7, [r1, #6]
    strb    r6, [r1, #8]
    strb    r0, [r1, #9]
    strb    r0, [r1, #10]
    mov     r0, r4
    bl      COMMIT_BATTLE_EFFECT
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, pc}

/* r0=flow, r1=cause user, r2=target, r3=PokeTypePair. */
effect_push_type:
    push    {r4, r5, r6, r7, lr}
    sub     sp, sp, #4
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    mov     r0, r4
    mov     r1, #FINAL_HANDEX_CHANGE_TYPE
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r1, r0
    strh    r7, [r1, #4]
    mov     r0, #0
    strb    r0, [r1, #6]
    strb    r6, [r1, #7]
    strb    r0, [r1, #8]
    strb    r0, [r1, #9]
    mov     r0, r4
    bl      COMMIT_BATTLE_EFFECT
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, pc}

/* r0=flow, r1=cause user, r2=target, r3=critical-rank increment. */
effect_push_crit_rank:
    push    {r4, r5, r6, r7, r8, r9, r10, r11, lr}
    sub     sp, sp, #4
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    mov     r0, r4
    mov     r1, r6
    bl      LOOK_UP_BATTLER
    mov     r8, r0
    ldrb    r9, [r8, #FINAL_BPP_CRIT_RANK]
    add     r9, r9, r7
    cmp     r9, #4
    movhi   r9, #4
    mov     r0, r4
    mov     r1, #FINAL_HANDEX_SET_RANK
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r10, r0
    strb    r6, [r10, #4]
    mov     r11, #1
1:
    mov     r0, r8
    mov     r1, r11
    bl      READ_BATTLER_FIELD
    add     r1, r10, r11
    add     r1, r1, #4
    strb    r0, [r1]
    add     r11, r11, #1
    cmp     r11, #8
    blo     1b
    strb    r9, [r10, #12]
    mov     r0, r4
    mov     r1, r10
    bl      COMMIT_BATTLE_EFFECT
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, r8, r9, r10, r11, pc}

/* r0=flow, r1=user, r2=side, r3=effect. */
effect_push_side_remove_one:
    push    {r4, r5, r6, r7, r8, lr}
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    mov     r0, r4
    mov     r1, #FINAL_HANDEX_SIDE_REMOVE
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r8, r0
    mov     r0, #0
    strb    r0, [r8, #4]
    strb    r0, [r8, #5]
    strb    r0, [r8, #6]
    strb    r0, [r8, #7]
    mov     r0, r7, lsr #3
    and     r1, r7, #7
    mov     r2, #1
    lsl     r2, r2, r1
    add     r0, r8, r0
    strb    r2, [r0, #4]
    strb    r6, [r8, #8]
    mov     r0, r4
    mov     r1, r8
    bl      COMMIT_BATTLE_EFFECT
    pop     {r4, r5, r6, r7, r8, pc}

/*
 * r0=flow, r1=user, r2=side, r3=effect,
 * entry [sp]=cont low, [sp,#4]=cont high.
 */
effect_push_side_add:
    ldr     ip, [sp]
    push    {r4, r5, r6, r7, r8, r9, lr}
    sub     sp, sp, #4
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    mov     r8, ip
    ldr     r9, [sp, #36]
    mov     r0, r4
    mov     r1, #FINAL_HANDEX_SIDE_ADD
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r1, r0
    str     r7, [r1, #4]
    str     r8, [r1, #8]
    str     r9, [r1, #12]
    str     r6, [r1, #16]
    mov     r0, r4
    bl      COMMIT_BATTLE_EFFECT
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, r8, r9, pc}
