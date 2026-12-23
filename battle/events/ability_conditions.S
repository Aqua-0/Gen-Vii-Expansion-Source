/* The event battler and the attacker can differ. Choose the predicate for the
 * current event before comparing its ID with the holder in r8.
 */
/* ------------------------------------------------------------------------- */
/* Shared ability checks and callbacks.                    */

event_battler_is_ability_holder:
    push    {r4, lr}
    mov     r0, #REM_EVAR_POKEID
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    moveq   r0, #1
    movne   r0, #0
    pop     {r4, pc}

attacker_is_ability_holder:
    push    {r4, lr}
    mov     r0, #REM_EVAR_ATK
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    moveq   r0, #1
    movne   r0, #0
    pop     {r4, pc}

/* r0=type; return a single type packed into both slots with the extension slot empty. */
expanded_ability_make_pure_type:
    and     r0, r0, #0x1f
    orr     r0, r0, r0, lsl #5
    ldr     r1, =0x4800
    orr     r0, r0, r1
    bx      lr
    .ltorg

/*
 * The damage-reaction event is only emitted for a connected move.  Excluding
 * substitute reactions and self-targets gives the reusable "real hit" test.
 */
expanded_ability_real_hit_on_owner:
    push    {r4, lr}
    mov     r0, #REM_EVAR_DEF
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     1f
    mov     r0, #REM_EVAR_ATK
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    beq     1f
    mov     r0, #EVAR_MIGAWARI_FLAG
    bl      READ_EVENT_FIELD
    cmp     r0, #0
    moveq   r0, #1
    movne   r0, #0
    pop     {r4, pc}
1:
    mov     r0, #0
    pop     {r4, pc}

expanded_ability_real_contact_hit_on_owner:
    push    {r4, lr}
    bl      expanded_ability_real_hit_on_owner
    cmp     r0, #0
    beq     1f
    mov     r0, #REM_EVAR_CONTACT
    bl      READ_EVENT_FIELD
    cmp     r0, #0
    movne   r0, #1
1:
    pop     {r4, pc}

expanded_ability_current_move_is_sound:
    mov     r1, #REM_WAZAFLAG_SOUND
    b       expanded_ability_current_move_has_flag

expanded_ability_current_move_is_wind:
    mov     r1, #REM_WAZAFLAG_WIND
    b       expanded_ability_current_move_has_flag

expanded_ability_current_move_is_contact:
    mov     r1, #REM_WAZAFLAG_CONTACT

/* r1=flag index. */
expanded_ability_current_move_has_flag:
    push    {r4, r5, lr}
    mov     r4, r1
    mov     r0, #REM_EVAR_WAZAID
    bl      READ_EVENT_FIELD
    uxth    r0, r0
    mov     r1, r4
    bl      CHECK_MOVE_FLAG
    cmp     r0, #0
    movne   r0, #1
    pop     {r4, r5, pc}

/* Gen VII capture-ball item IDs. */
expanded_ability_is_ball_item:
    cmp     r0, #1
    blo     1f
    cmp     r0, #16
    movls   r0, #1
    bxls    lr
    ldr     r1, =492
    cmp     r0, r1
    blo     1f
    ldr     r1, =500
    cmp     r0, r1
    movls   r0, #1
    bxls    lr
    ldr     r1, =576
    cmp     r0, r1
    moveq   r0, #1
    bxeq    lr
    ldr     r1, =851
    cmp     r0, r1
    moveq   r0, #1
    bxeq    lr
1:
    mov     r0, #0
    bx      lr
    .ltorg

/* r0=Ability ID; return whether Neutralizing Gas must leave it active. */
ability_ignores_neutralizing_gas:
    cmp     r0, #121                /* Multitype */
    beq     8f
    cmp     r0, #176                /* Stance Change */
    beq     8f
    cmp     r0, #197                /* Shields Down */
    beq     8f
    cmp     r0, #208                /* Schooling */
    beq     8f
    cmp     r0, #209                /* Disguise */
    beq     8f
    cmp     r0, #210                /* Battle Bond */
    beq     8f
    cmp     r0, #211                /* Power Construct */
    beq     8f
    cmp     r0, #213                /* Comatose */
    beq     8f
    cmp     r0, #225                /* RKS System */
    beq     8f
    cmp     r0, #241                /* Gulp Missile */
    beq     8f
    cmp     r0, #248                /* Ice Face */
    beq     8f
    cmp     r0, #256                /* Neutralizing Gas */
    beq     8f
    ldr     r1, =258
    cmp     r0, r1                  /* Hunger Switch */
    beq     8f
    ldr     r1, =266
    cmp     r0, r1                  /* As One */
    beq     8f
    ldr     r1, =267
    cmp     r0, r1
    beq     8f
    ldr     r1, =278
    cmp     r0, r1                  /* Zero to Hero */
    beq     8f
    ldr     r1, =279
    cmp     r0, r1                  /* Commander */
    beq     8f
    ldr     r1, =307
    cmp     r0, r1                  /* Terapagos Ability family */
    blo     9f
    ldr     r1, =309
    cmp     r0, r1
    bls     8f
9:
    mov     r0, #0
    bx      lr
8:
    mov     r0, #1
    bx      lr
    .ltorg

/*
 * Lingering Aroma observes the same immutable identities as the stock Mummy
 * family, extended with modern form-defining and composite Abilities.
 * r0=current Ability; return one if it may be replaced.
 */
can_replace_ability:
    cmp     r0, #0
    beq     9f
    cmp     r0, #121                /* Multitype */
    beq     9f
    cmp     r0, #176                /* Stance Change */
    beq     9f
    cmp     r0, #197                /* Shields Down */
    beq     9f
    cmp     r0, #208                /* Schooling */
    beq     9f
    cmp     r0, #209                /* Disguise */
    beq     9f
    cmp     r0, #210                /* Battle Bond */
    beq     9f
    cmp     r0, #211                /* Power Construct */
    beq     9f
    cmp     r0, #213                /* Comatose */
    beq     9f
    cmp     r0, #225                /* RKS System */
    beq     9f
    cmp     r0, #241                /* Gulp Missile */
    beq     9f
    cmp     r0, #248                /* Ice Face */
    beq     9f
    cmp     r0, #256                /* Neutralizing Gas */
    beq     9f
    ldr     r1, =258
    cmp     r0, r1                  /* Hunger Switch */
    beq     9f
    ldr     r1, =266
    cmp     r0, r1                  /* As One */
    beq     9f
    ldr     r1, =267
    cmp     r0, r1
    beq     9f
    ldr     r1, =278
    cmp     r0, r1                  /* Zero to Hero */
    beq     9f
    ldr     r1, =279
    cmp     r0, r1                  /* Commander */
    beq     9f
    ldr     r1, =307
    cmp     r0, r1                  /* Tera Shift */
    beq     9f
    ldr     r1, =309
    cmp     r0, r1                  /* Teraform Zero */
    beq     9f
    mov     r0, #1
    bx      lr
9:
    mov     r0, #0
    bx      lr
    .ltorg

/*
 * As One's Unnerve half.  A skip callback receives:
 * r0=my factor, r1=flow, r2=candidate factor type, r3=event,
 * [sp]=candidate sub-ID, [sp,#4]=candidate poke ID.
 */
expanded_ability_as_one_skip_check:
    ldr     ip, [sp]
    ldr     r3, [sp, #4]
    push    {r4, r5, r6, r7, r8, lr}
    mov     r4, r0
    mov     r5, r1
    mov     r6, ip
    mov     r7, r3
    cmp     r2, #REM_FACTOR_ITEM
    bne     9f
    nop                              /* As One is not suppressed by Gas. */
    nop
    nop
    ldrb    r8, [r4, #0x3a]
    ldr     r0, [r5, #4]
    mov     r1, r8
    mov     r2, r7
    bl      ARE_ALLIES
    cmp     r0, #0
    bne     9f
    mov     r0, r6
    bl      effect_is_berry
    cmp     r0, #0
    movne   r0, #1
    pop     {r4, r5, r6, r7, r8, pc}
9:
    mov     r0, #0
    pop     {r4, r5, r6, r7, r8, pc}

/* Ignore only the current status move's target Ability factors. */
expanded_ability_mycelium_skip_check:
    ldr     ip, [sp, #4]
    push    {r4, r5, r6, lr}
    mov     r4, r2
    mov     r5, ip
    cmp     r4, #REM_FACTOR_ABILITY
    bne     9f
    mov     r0, #REM_EVAR_DEF
    bl      READ_EVENT_FIELD
    cmp     r0, r5
    moveq   r0, #1
    movne   r0, #0
    pop     {r4, r5, r6, pc}
9:
    mov     r0, #0
    pop     {r4, r5, r6, pc}
