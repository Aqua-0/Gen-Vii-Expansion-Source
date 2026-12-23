/*
 * Commander and its linked Order Up route need more space than the frozen
 * complete-Ability block has before the optional Zygarde/runtime-fix layers.
 * Keep the established hook and helper addresses stable and place the paired
 * state machine in a later executable reserve.
 *
 * Commander factor work:
 *   +0x1c = paired Dondozo poke ID + 1 (zero means unpaired)
 *   +0x20 = normalized Tatsugiri form (0/1/2)
 */
.section .text.extended_commander, "ax", %progbits

/*
 * Order Up is intercepted before the carried final-move dispatcher so it
 * consumes the exact live Commander pairing rather than merely finding any
 * allied Tatsugiri. Forms 3..5 are the local Mega rows corresponding to the
 * same Curly/Droopy/Stretchy order as forms 0..2.
 */
expanded_ability_order_up:
    cmp     r6, #REM_EVENT_DAMAGE_END_HIT_L1
    bne     finish_ability_event
    bl      attacker_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    bl      LOOK_UP_BATTLER
    ldrh    r0, [r0, #FINAL_BPP_SPECIES]
    ldr     ip, =977
    cmp     r0, ip
    bne     finish_ability_event

    bl      expanded_ability_get_factor_head
    mov     r9, r0
1:
    cmp     r9, #0
    beq     finish_ability_event
    ldrb    r0, [r9, #0x10]
    cmp     r0, #REM_FACTOR_ABILITY
    bne     3f
    ldrh    r0, [r9, #0x38]
    ldr     ip, =279
    cmp     r0, ip
    bne     3f
    ldr     r0, [r9, #0x1c]
    add     r1, r8, #1
    cmp     r0, r1
    bne     3f

    ldr     r0, [r9, #0x20]
    mov     r3, #1
    cmp     r0, #1
    moveq   r3, #2
    cmp     r0, #2
    moveq   r3, #5
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    bl      queue_stat_change
    b       finish_ability_event
3:
    ldr     r9, [r9, #4]
    b       1b

/*
 * Modern Commander removes Tatsugiri from ordinary battle participation.
 * Gen VII has no Commander presentation command, so the model stays rendered;
 * gameplay state is paired explicitly:
 *   - Tatsugiri is immune to move targeting and has no client action slot;
 *   - both partners reject forced switching;
 *   - Dondozo receives a self-dependent native trap, retaining the lock even
 *     if Tatsugiri later faints;
 *   - Dondozo's death/out event releases the exact Tatsugiri.
 */
expanded_ability_commander:
    cmp     r6, #REM_EVENT_MEMBER_IN
    beq     expanded_ability_commander_member_in

    ldr     r9, [r4, #0x1c]
    cmp     r9, #0
    beq     finish_ability_event
    sub     r9, r9, #1

    cmp     r6, #REM_EVENT_NOEFFECT_ABILITY
    beq     expanded_ability_commander_noeffect
    cmp     r6, #REM_EVENT_WAZA_EXECUTE_CHECK_1ST
    beq     expanded_ability_commander_fail_pending_move
    cmp     r6, #REM_EVENT_CHECK_PUSHOUT
    beq     expanded_ability_commander_check_pushout
    cmp     r6, #REM_EVENT_TURN_END
    beq     expanded_ability_commander_turn_end
    cmp     r6, #REM_EVENT_MEMBER_OUT_FIXED
    beq     expanded_ability_commander_release_event
    cmp     r6, #REM_EVENT_DEAD_AFTER
    beq     expanded_ability_commander_release_event
    b       finish_ability_event

expanded_ability_commander_member_in:
    ldr     r0, [r4, #0x1c]
    cmp     r0, #0
    bne     finish_ability_event

    /* Commander is species-specific: the factor owner must be Tatsugiri. */
    mov     r0, r5
    mov     r1, r8
    bl      find_active_battler
    cmp     r0, #0
    beq     finish_ability_event
    mov     r10, r0
    ldrh    r0, [r10, #FINAL_BPP_SPECIES]
    ldr     ip, =978
    cmp     r0, ip
    bne     finish_ability_event
    ldrb    r11, [r10, #FINAL_BPP_FORM]
    cmp     r11, #3
    subhs   r11, r11, #3
    cmp     r11, #2
    movhi   r11, #0

    mov     r9, #0
1:
    cmp     r9, #24
    bhs     finish_ability_event
    cmp     r9, r8
    beq     3f
    mov     r0, r5
    mov     r1, r9
    bl      find_active_battler
    cmp     r0, #0
    beq     3f
    ldrh    r0, [r0, #FINAL_BPP_SPECIES]
    ldr     ip, =977
    cmp     r0, ip
    bne     3f
    ldr     r0, [r5, #4]
    mov     r1, r8
    mov     r2, r9
    bl      ARE_ALLIES
    cmp     r0, #0
    beq     3f
    mov     r0, r9
    mov     r1, r4
    bl      expanded_ability_commander_dondozo_claimed
    cmp     r0, #0
    bne     3f

    add     r0, r9, #1
    str     r0, [r4, #0x1c]
    str     r11, [r4, #0x20]

    /* All five ordinary stats rise by two once, for this exact pairing. */
    mov     r10, #1
2:
    mov     r0, r5
    mov     r1, r8
    mov     r2, r9
    mov     r3, r10
    mov     r11, #2
    str     r11, [sp]
    bl      queue_stat_change_with_stack_amount
    add     r10, r10, #1
    cmp     r10, #6
    blo     2b

    /* Dondozo stays locked even if the Commander factor later disappears. */
    mov     r0, r5
    mov     r1, r8
    mov     r2, r9
    mov     r3, r9
    bl      effect_push_trap

    b       finish_ability_event
3:
    add     r9, r9, #1
    b       1b

expanded_ability_commander_noeffect:
    mov     r0, #REM_EVAR_DEF
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_ability_event
    mov     r0, #REM_EVAR_NOEFFECT
    mov     r1, #1
    bl      WRITE_EVENT_FIELD
    b       finish_ability_event

/*
 * If Dondozo entered after this turn's actions were submitted, the client
 * could not have auto-filled Tatsugiri yet. Cancel that one already-queued
 * move before PP loss; following turns are omitted by the client action gate.
 */
expanded_ability_commander_fail_pending_move:
    mov     r0, #REM_EVAR_POKEID
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_ability_event
    mov     r0, #REM_EVAR_FAIL_CAUSE
    mov     r1, #REM_WAZAFAIL_ABILITY
    bl      WRITE_EVENT_FIELD
    b       finish_ability_event

expanded_ability_commander_check_pushout:
    mov     r0, #REM_EVAR_DEF
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    cmpne   r0, r9
    bne     finish_ability_event
    mov     r0, #REM_EVAR_FAIL
    mov     r1, #1
    bl      WRITE_EVENT_FIELD
    b       finish_ability_event

expanded_ability_commander_turn_end:
    /* Validate the stored partner before carrying the lock into a new turn. */
    mov     r0, r5
    mov     r1, r9
    bl      find_active_battler
    cmp     r0, #0
    beq     expanded_ability_commander_release
    mov     r10, r0
    ldrh    r0, [r10, #FINAL_BPP_SPECIES]
    ldr     ip, =977
    cmp     r0, ip
    bne     expanded_ability_commander_release
    ldr     r0, [r5, #4]
    mov     r1, r8
    mov     r2, r9
    bl      ARE_ALLIES
    cmp     r0, #0
    beq     expanded_ability_commander_release

    /* Recreate a removed trap while the live pair still owns this factor. */
    mov     r0, r10
    mov     r1, #FINAL_SICK_TRAP
    bl      CHECK_BATTLER_STATUS
    cmp     r0, #0
    bne     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    mov     r2, r9
    mov     r3, r9
    bl      effect_push_trap
    b       finish_ability_event

expanded_ability_commander_release_event:
    mov     r0, #REM_EVAR_POKEID
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    cmpne   r0, r9
    bne     finish_ability_event

expanded_ability_commander_release:
    mov     r0, #0
    str     r0, [r4, #0x1c]
    str     r0, [r4, #0x20]
    b       finish_ability_event

/*
 * r0=Dondozo ID, r1=current Commander factor.
 * Return one if another live Commander factor already owns that Dondozo.
 */
expanded_ability_commander_dondozo_claimed:
    push    {r4, r5, r6, lr}
    mov     r4, r0
    mov     r5, r1
    bl      expanded_ability_get_factor_head
    mov     r6, r0
1:
    cmp     r6, #0
    beq     3f
    cmp     r6, r5
    beq     2f
    ldrb    r0, [r6, #0x10]
    cmp     r0, #REM_FACTOR_ABILITY
    bne     2f
    ldrh    r0, [r6, #0x38]
    ldr     ip, =279
    cmp     r0, ip
    bne     2f
    ldr     r0, [r6, #0x1c]
    sub     r0, r0, #1
    cmp     r0, r4
    moveq   r0, #1
    popeq   {r4, r5, r6, pc}
2:
    ldr     r6, [r6, #4]
    b       1b
3:
    mov     r0, #0
    pop     {r4, r5, r6, pc}

/* Return the relocated EVENT system's live factor-list head. */
expanded_ability_get_factor_head:
1:
    adr     r0, 1b
    ldr     r1, =1b - REM_EVENT_SYSTEM_LITERAL
    sub     r0, r0, r1
    ldr     r0, [r0]
    cmp     r0, #0
    ldrne   r0, [r0, #4]
    bx      lr

/*
 * forced action check route.  The stock recharge flag cannot
 * represent Commander: it is consumed once per turn and produces a Skip
 * action/recoil message.  A paired Tatsugiri instead receives the same NULL
 * action used for a non-participating battler, so doubles selection advances
 * directly to Dondozo and only Dondozo enters the server action order.
 *
 * Hook context after the retail prologue:
 *   r6 = candidate BTL_POKEPARAM, r4 = output BTL_ACTION_PARAM (nullable).
 */
.global expanded_ability_client_commander_action_route
.type expanded_ability_client_commander_action_route, %function
expanded_ability_client_commander_action_route:
    mov     r0, r6
    bl      expanded_ability_client_commander_is_swallowed
    cmp     r0, #0
    beq     1f
    cmp     r4, #0
    movne   r0, r4
    blne    CLEAR_BATTLE_ACTION
    mov     r0, #1
    b       REM_CLIENT_ACTION_FORCE_RETURN
1:
    mov     r0, r6                 /* displaced mov r0, r1 */
    b       REM_CLIENT_ACTION_FORCE_CONTINUE
.size expanded_ability_client_commander_action_route, . - expanded_ability_client_commander_action_route

/*
 * r0=candidate BPP. Return nonzero only for an exactly paired Tatsugiri
 * factor. Target-menu position lookup legitimately returns null for empty
 * battlefield positions, so preserve that stock unavailable-target result
 * without entering the species reader.
 */
expanded_ability_client_commander_is_swallowed:
    cmp     r0, #0
    bxeq    lr
    push    {r4, lr}
    bl      expanded_ability_commander_swallowed_partner
    pop     {r4, pc}

/*
 * r0=candidate BPP. Return the paired Dondozo ID plus one, or zero when the
 * candidate is not the exact owner of a live Commander pairing.
 */
expanded_ability_commander_swallowed_partner:
    push    {r4, r5, r6, lr}
    ldrh    r1, [r0, #FINAL_BPP_SPECIES]
    ldr     ip, =978
    cmp     r1, ip
    bne     3f
    ldrb    r5, [r0, #FINAL_BPP_ID]
    bl      expanded_ability_get_factor_head
    mov     r4, r0
1:
    cmp     r4, #0
    beq     3f
    ldrb    r0, [r4, #0x10]
    cmp     r0, #REM_FACTOR_ABILITY
    bne     2f
    ldrh    r0, [r4, #0x38]
    ldr     ip, =279
    cmp     r0, ip
    bne     2f
    ldrb    r0, [r4, #0x3a]
    cmp     r0, r5
    bne     2f
    ldr     r0, [r4, #0x1c]
    cmp     r0, #0
    popne   {r4, r5, r6, pc}
2:
    ldr     r4, [r4, #4]
    b       1b
3:
    mov     r0, #0
    pop     {r4, r5, r6, pc}

/*
 * target selection route, immediately after the retail
 * position-to-BPP lookup.  Returning a null BPP uses the stock unavailable
 * target path: the Commander remains rendered, but receives no cursor pane.
 */
.global expanded_ability_client_commander_target_route
.type expanded_ability_client_commander_target_route, %function
expanded_ability_client_commander_target_route:
    push    {r0, r1, r2, r3, ip, lr}
    bl      expanded_ability_client_commander_is_swallowed
    cmp     r0, #0
    pop     {r0, r1, r2, r3, ip, lr}
    movne   r0, #0
    movs    r8, r0                 /* displaced movs r8, r0 */
    b       REM_CLIENT_TARGET_MENU_CONTINUE
.size expanded_ability_client_commander_target_route, . - expanded_ability_client_commander_target_route

/*
 * target registration route, immediately after
 * initial target selection and before all Follow Me / Ability
 * redirection.  This protects AI, random, spread, and stale client targets in
 * addition to the manual target-menu filter.
 */
.global expanded_ability_server_commander_target_route
.type expanded_ability_server_commander_target_route, %function
expanded_ability_server_commander_target_route:
    push    {r0, r1, r2, r3, ip, lr}
    mov     r0, r4                 /* battle state */
    mov     r1, r8                 /* attacker BPP */
    mov     r2, r7                 /* generated PokeSet */
    bl      expanded_ability_server_commander_filter_targets
    pop     {r0, r1, r2, r3, ip, lr}
    mov     r0, r7                 /* displaced mov r0, r7 */
    b       REM_SERVER_TARGET_FILTER_CONTINUE
.size expanded_ability_server_commander_target_route, . - expanded_ability_server_commander_target_route

/*
 * r0=battle state, r1=attacker BPP, r2=generated PokeSet.
 *
 * Multi-target sets omit swallowed Tatsugiri and reduce countMax so a move
 * hitting Dondozo alone is not incorrectly treated as spread damage.  A
 * single opposing target that became stale or was chosen by AI/random logic
 * is replaced with the exact paired Dondozo.  A single allied target is
 * removed and retains countMax=1, allowing the stock removed-all failure path.
 */
expanded_ability_server_commander_filter_targets:
    push    {r4, r5, r6, r7, r8, r9, r10, r11, lr}
    sub     sp, sp, #4
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    ldrb    r7, [r6, #REM_POKESET_COUNT]
    mov     r8, #0
1:
    ldrb    r0, [r6, #REM_POKESET_COUNT]
    cmp     r8, r0
    bhs     8f
    ldr     r9, [r6, r8, lsl #2]
    cmp     r9, #0
    beq     7f
    mov     r0, r9
    bl      expanded_ability_commander_swallowed_partner
    cmp     r0, #0
    beq     7f
    sub     r10, r0, #1

    /* Reject stale factor state unless its Dondozo is still active. */
    mov     r0, r4
    mov     r1, r10
    bl      find_active_battler
    mov     r11, r0
    cmp     r11, #0
    beq     7f
    ldrh    r0, [r11, #FINAL_BPP_SPECIES]
    ldr     ip, =977
    cmp     r0, ip
    bne     7f

    cmp     r7, #1
    bne     4f

    /* Opposing single-target actions follow the pair to Dondozo. */
    ldr     r0, [r4, #4]
    ldrb    r1, [r5, #FINAL_BPP_ID]
    ldrb    r2, [r9, #FINAL_BPP_ID]
    bl      ARE_ALLIES
    cmp     r0, #0
    streq   r11, [r6]
    beq     8f

    /* An allied move cannot select the hidden Commander. */
    mov     r0, #0
    str     r0, [r6]
    strb    r0, [r6, #REM_POKESET_COUNT]
    b       8f

    /* Remove one entry and compact the pointer array in-place. */
4:
    ldrb    r0, [r6, #REM_POKESET_COUNT]
    sub     r1, r0, #1
    mov     r2, r8
5:
    cmp     r2, r1
    bhs     6f
    add     r3, r2, #1
    ldr     ip, [r6, r3, lsl #2]
    str     ip, [r6, r2, lsl #2]
    add     r2, r2, #1
    b       5b
6:
    mov     r0, #0
    str     r0, [r6, r1, lsl #2]
    strb    r1, [r6, #REM_POKESET_COUNT]
    ldrb    r0, [r6, #REM_POKESET_COUNT_MAX]
    cmp     r0, #0
    subne   r0, r0, #1
    strb    r0, [r6, #REM_POKESET_COUNT_MAX]
    b       1b                      /* inspect the entry shifted into r8 */
7:
    add     r8, r8, #1
    b       1b
8:
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, r8, r9, r10, r11, pc}
