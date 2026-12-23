/* The event subject can differ from the attacker. Check the relevant ID
 * against r8 before changing the current move.
 */
/* ------------------------------------------------------------------------- */
/* Shared battle-command and state helpers.                                  */

attacker_is_move_user:
    push    {r4, lr}
    mov     r0, #FINAL_EVAR_ATK
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    moveq   r0, #1
    movne   r0, #0
    pop     {r4, pc}

event_battler_is_move_user:
    push    {r4, lr}
    mov     r0, #FINAL_EVAR_POKEID
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    moveq   r0, #1
    movne   r0, #0
    pop     {r4, pc}

effect_set_fail:
    push    {r4, lr}
    mov     r0, #FINAL_EVAR_FAIL_CAUSE
    mov     r1, #FINAL_FAIL_OTHER
    bl      WRITE_EVENT_FIELD
    pop     {r4, pc}

/* r0=flow, r1=poke id; return active BPP or zero. */
find_active_battler:
    push    {r4, r5, r6, lr}
    mov     r4, r0
    mov     r5, r1
    bl      FIND_OCCUPIED_POSITION
    cmp     r0, #4
    movhs   r0, #0
    pophs   {r4, r5, r6, pc}
    mov     r0, r4
    mov     r1, r5
    bl      LOOK_UP_BATTLER
    pop     {r4, r5, r6, pc}

/* r0=flow, r1=poke id; return party BPP pointer (including fainted). */
find_battler_including_bench:
    ldr     r0, [r0, #8]
    add     r0, r0, #0x84
    ldr     r0, [r0, r1, lsl #2]
    bx      lr

/* Return first poke ID of the six-member client block containing r0. */
effect_party_base:
    cmp     r0, #6
    movlo   r0, #0
    bxlo    lr
    cmp     r0, #12
    movlo   r0, #6
    bxlo    lr
    cmp     r0, #18
    movlo   r0, #12
    movhs   r0, #18
    bx      lr

/* Return first fainted ally ID, or 24 if there is none. */
find_first_fainted_ally:
    push    {r4, r5, r6, lr}
    mov     r4, r5
    mov     r0, r8
    bl      effect_party_base
    mov     r5, r0
    add     r6, r5, #6
1:
    cmp     r5, r6
    bhs     2f
    cmp     r5, r8
    beq     3f
    mov     r0, r4
    mov     r1, r5
    bl      find_battler_including_bench
    cmp     r0, #0
    beq     3f
    bl      IS_FAINTED
    cmp     r0, #0
    movne   r0, r5
    popne   {r4, r5, r6, pc}
3:
    add     r5, r5, #1
    b       1b
2:
    mov     r0, #24
    pop     {r4, r5, r6, pc}

/* Clear a persistent target state when its party member is no longer active. */
effect_validate_stored_target:
    push    {r4, lr}
    ldr     r1, [r4, #0x1c]
    mov     r0, r5
    bl      FIND_OCCUPIED_POSITION
    cmp     r0, #4
    movhs   r0, #0
    strhs   r0, [r4, #0x20]
    strhs   r0, [r4, #0x34]
    pop     {r4, pc}

/* r0=BPP; return whether any ordinary stat stage is above neutral. */
effect_any_rank_above:
    push    {r4, r5, r6, lr}
    mov     r4, r0
    mov     r5, #1
1:
    mov     r0, r4
    mov     r1, r5
    bl      READ_BATTLER_FIELD
    cmp     r0, #6
    movhi   r0, #1
    pophi   {r4, r5, r6, pc}
    add     r5, r5, #1
    cmp     r5, #8
    blo     1b
    mov     r0, #0
    pop     {r4, r5, r6, pc}

/* r0=BPP; return whether any ordinary stat stage is below neutral. */
effect_any_rank_below:
    push    {r4, r5, r6, lr}
    mov     r4, r0
    mov     r5, #1
1:
    mov     r0, r4
    mov     r1, r5
    bl      READ_BATTLER_FIELD
    cmp     r0, #6
    movlo   r0, #1
    poplo   {r4, r5, r6, pc}
    add     r5, r5, #1
    cmp     r5, #8
    blo     1b
    mov     r0, #0
    pop     {r4, r5, r6, pc}

/* r0=flow, r1=poke, r2=denominator; true iff HP > maxHP/denominator. */
effect_hp_above_fraction:
    push    {r4, r5, r6, lr}
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    bl      LOOK_UP_BATTLER
    mov     r5, r0
    mov     r1, #FINAL_BPP_HP
    bl      READ_BATTLER_FIELD
    mov     r4, r0
    mov     r0, r5
    mov     r1, r6
    bl      DIVIDE_MAX_HP
    cmp     r4, r0
    movhi   r0, #1
    movls   r0, #0
    pop     {r4, r5, r6, pc}

/* Gen VII berry item ranges. */
effect_is_berry:
    cmp     r0, #149
    blo     1f
    cmp     r0, #212
    movls   r0, #1
    bxls    lr
1:
    ldr     ip, =686
    cmp     r0, ip
    blo     2f
    ldr     ip, =688
    cmp     r0, ip
    movls   r0, #1
    bxls    lr
2:
    mov     r0, #0
    bx      lr
    .ltorg

effect_any_active_berry:
    push    {r4, r5, r6, lr}
    mov     r4, #0
1:
    mov     r0, r5
    mov     r1, r4
    bl      find_active_battler
    cmp     r0, #0
    beq     2f
    ldrh    r0, [r0, #FINAL_BPP_ITEM]
    bl      effect_is_berry
    cmp     r0, #0
    movne   r0, #1
    popne   {r4, r5, r6, pc}
2:
    add     r4, r4, #1
    cmp     r4, #24
    blo     1b
    mov     r0, #0
    pop     {r4, r5, r6, pc}

/*
 * Remove a berry then activate it on the target.
 * r0=flow, r1=command owner, r2=target, r3=item.
 */
effect_consume_and_activate_berry:
    push    {r4, r5, r6, r7, lr}
    sub     sp, sp, #4
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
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
    mov     r0, r4
    mov     r1, #FINAL_HANDEX_ITEM_SP
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r1, r0
    ldr     r0, [r1]
    orr     r0, r0, #0x800000
    str     r0, [r1]
    strb    r6, [r1, #4]
    mov     r0, #1
    strb    r0, [r1, #5]
    strh    r7, [r1, #6]
    mov     r0, r4
    bl      COMMIT_BATTLE_EFFECT
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, pc}
