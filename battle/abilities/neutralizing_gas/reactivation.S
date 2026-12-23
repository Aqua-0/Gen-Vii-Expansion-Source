/*
 * Neutralizing Gas exit reactivation.
 *
 * Gas suppression is derived from the live Ability-factor list, so there is
 * deliberately no persistent global flag.  The two member-out capture routes
 * wrap the retail dependency cleanup and remember only the exact transition
 * from "Gas present" to "no Gas present."  Their finalize routes run after
 * battler removal, keeping the departing battler out of Intimidate and other
 * target searches.  Ability replacement uses the same transition after the
 * new factor has been registered.
 */
    .section .text.runtime_gas_reactivation, "ax", %progbits
    .balign 4

/* r0=battle state, r1=departing BPP; remove factors and return last-Gas exit. */
    .type expanded_ability_gas_remove_and_test, %function
expanded_ability_gas_remove_and_test:
    push    {r4, r5, r6, lr}
    mov     r4, r0
    mov     r5, r1
    bl      expanded_ability_neutralizing_gas_active
    mov     r6, r0
    mov     r0, r4
    mov     r1, r5
    bl      CLEAR_BATTLER_EFFECTS
    cmp     r6, #0
    beq     1f
    bl      expanded_ability_neutralizing_gas_active
    cmp     r0, #0
    moveq   r0, #1
    movne   r0, #0
    pop     {r4, r5, r6, pc}
1:
    mov     r0, #0
    pop     {r4, r5, r6, pc}
    .size expanded_ability_gas_remove_and_test, .-expanded_ability_gas_remove_and_test

/*
 * Replaces the battler effect cleanup call in the switch-out handler.
 * r8 is dead after that call until the function restores its saved registers,
 * so it safely carries the one-bit transition to the finalize route.
 */
    .global expanded_ability_gas_member_out_capture
    .type expanded_ability_gas_member_out_capture, %function
expanded_ability_gas_member_out_capture:
    bl      expanded_ability_gas_remove_and_test
    mov     r8, r0
    b       RUNTIME_MEMBER_OUT_CAPTURE_CONT
    .size expanded_ability_gas_member_out_capture, .-expanded_ability_gas_member_out_capture

/*
 * Replaces the tail sequence immediately before battler removal.
 * The stock member-out frame is still live here.
 */
    .global expanded_ability_gas_member_out_finalize
    .type expanded_ability_gas_member_out_finalize, %function
expanded_ability_gas_member_out_finalize:
    add     r0, r4, #0x1000
    add     r0, r0, #0x60
    mov     r1, r7
    bl      RUNTIME_MEMBER_OUT_FINALIZE_CONT
    cmp     r8, #0
    beq     1f
    mov     r0, r4
    mvn     r1, #0
    bl      expanded_ability_gas_replay_active_abilities
1:
    pop     {r4, r5, r6, r7, r8, pc}
    .size expanded_ability_gas_member_out_finalize, .-expanded_ability_gas_member_out_finalize

/*
 * The faint path carries isKillCountInc in bit 0 of r8.  Bit 1 is unused and
 * survives until immediately after the retail battler removal call.
 */
    .global expanded_ability_gas_dead_capture
    .type expanded_ability_gas_dead_capture, %function
expanded_ability_gas_dead_capture:
    bl      expanded_ability_gas_remove_and_test
    orr     r8, r8, r0, lsl #1
    b       RUNTIME_DEAD_CAPTURE_CONT
    .size expanded_ability_gas_dead_capture, .-expanded_ability_gas_dead_capture

    .global expanded_ability_gas_dead_finalize
    .type expanded_ability_gas_dead_finalize, %function
expanded_ability_gas_dead_finalize:
    tst     r8, #2
    beq     1f
    mov     r0, r5
    mvn     r1, #0
    bl      expanded_ability_gas_replay_active_abilities
1:
    bic     r8, r8, #2
    cmp     r8, #0
    b       RUNTIME_DEAD_FINALIZE_CONT
    .size expanded_ability_gas_dead_finalize, .-expanded_ability_gas_dead_finalize

/*
 * Replaces the new-Ability load after ability registration.
 * If Ability 256 was the last Gas factor, replaying all active owners also
 * supplies the changed Pokemon's normal ability change notification;
 * otherwise the displaced stock comparison and single notification remain.
 */
    .global expanded_ability_gas_ability_change_gate
    .type expanded_ability_gas_ability_change_gate, %function
expanded_ability_gas_ability_change_gate:
    cmp     r6, #RUNTIME_NEUTRALIZING_GAS
    bne     1f
    bl      expanded_ability_neutralizing_gas_active
    cmp     r0, #0
    bne     1f
    mov     r0, r5
    ldrb    r1, [r4, #8]
    bl      expanded_ability_gas_replay_active_abilities
    b       RUNTIME_ABILITY_CHANGE_DONE
1:
    ldrh    r0, [r4, #6]
    b       RUNTIME_ABILITY_CHANGE_COMPARE
    .size expanded_ability_gas_ability_change_gate, .-expanded_ability_gas_ability_change_gate

/*
 * r0=battle state, r1=newly changed poke ID (0xffffffff for none).
 *
 * Build the same agility-ordered set used for simultaneous member-in effects,
 * but include only live, currently-effective, Gas-suppressible Abilities.
 * The newly changed owner is included even when its new Ability is a Gas
 * exception, because it still needs the stock gained-Ability notification.
 * ability change is the retail "Ability became active" event family:
 * Intimidate, weather setters, terrain setters, Unnerve, Drive, and similar
 * handlers already register there and retain their normal owner checks.
 */
    .global expanded_ability_gas_replay_active_abilities
    .type expanded_ability_gas_replay_active_abilities, %function
expanded_ability_gas_replay_active_abilities:
    push    {r4, r5, r6, r7, r8, r9, r10, lr}
    sub     sp, sp, #16
    mov     r4, r0
    mov     r8, r1
    mov     r5, #0
    mov     r6, #0

/* Gather packed (agility << 8) | pokeID entries. */
1:
    cmp     r6, #RUNTIME_ACTIVE_POKE_ID_COUNT
    bhs     3f
    mov     r0, r4
    mov     r1, r6
    bl      find_active_battler
    movs    r7, r0
    beq     2f
    bl      IS_FAINTED
    cmp     r0, #0
    bne     2f
    mov     r0, r7
    mov     r1, #REM_BPP_ABILITY_EFFECTIVE
    bl      READ_BATTLER_FIELD
    cmp     r0, #0
    beq     2f
    cmp     r6, r8
    beq     12f
    bl      ability_ignores_neutralizing_gas
    cmp     r0, #0
    bne     2f
12:
    mov     r0, r4
    mov     r1, r7
    mov     r2, #1
    bl      CALCULATE_SPEED
    uxth    r0, r0
    orr     r0, r6, r0, lsl #8
    str     r0, [sp, r5, lsl #2]
    add     r5, r5, #1
    cmp     r5, #RUNTIME_MAX_FRONT_POKEMON
    bhs     3f
2:
    add     r6, r6, #1
    b       1b

/* Sort descending by agility, randomizing exact ties like PokeSet. */
3:
    mov     r6, #0
4:
    cmp     r6, r5
    bhs     8f
    add     r7, r6, #1
5:
    cmp     r7, r5
    bhs     7f
    ldr     r9, [sp, r6, lsl #2]
    ldr     r10, [sp, r7, lsl #2]
    mov     r0, r9, lsr #8
    mov     r1, r10, lsr #8
    cmp     r1, r0
    bhi     6f
    bne     9f
    mov     r0, #2
    bl      ROLL_BELOW
    cmp     r0, #0
    beq     9f
6:
    str     r10, [sp, r6, lsl #2]
    str     r9, [sp, r7, lsl #2]
9:
    add     r7, r7, #1
    b       5b
7:
    add     r6, r6, #1
    b       4b

/* Broadcast the gained-Ability event once for each ordered owner. */
8:
    mov     r6, #0
10:
    cmp     r6, r5
    bhs     11f
    ldr     r10, [sp, r6, lsl #2]
    uxtb    r7, r10
    add     r8, r4, #0x1c00
    add     r8, r8, #0x124
    mov     r0, r8
    bl      SAVE_EFFECT_QUEUE_STATE
    mov     r9, r0
    bl      SAVE_EVENT_FIELDS
    mov     r0, #REM_EVAR_POKEID
    mov     r1, r7
    bl      SET_FIXED_EVENT_FIELD
    mov     r0, r4
    mov     r1, #REM_EVENT_CHANGE_ABILITY_AFTER
    bl      DISPATCH_BATTLE_EVENT
    bl      RESTORE_EVENT_FIELDS
    str     r9, [r8]
    add     r6, r6, #1
    b       10b
11:
    add     sp, sp, #16
    pop     {r4, r5, r6, r7, r8, r9, r10, pc}
    .size expanded_ability_gas_replay_active_abilities, .-expanded_ability_gas_replay_active_abilities

/*
 * Post-hit move audit.
 *
 * DAMAGEPROC_END_HIT_REAL (158) publishes the struck Pokemon in TARGET1;
 * DEF is not part of that event contract.  The frozen final-move layer used
 * DEF for Jaw Lock, Rage Fist, Syrup Bomb, Dire Claw, and Alluring Voice.
 * Toxic Chain in the frozen complete-Ability layer made the same assumption.
 * This terminal dispatcher overrides those routes without changing the
 * accepted lower layers.
 *
 * Common status secondaries belong to WAZA_SICK (123), where the retail
 * pipeline has already installed ATK, DEF, SICKID, SICKCONT, and CHANCE.
 * Keeping Dire Claw, Burning Jealousy, and Alluring Voice in that phase lets
 * Shield Dust, Serene Grace, Sheer Force, Substitute/status checks, and the
 * ordinary chance roll retain their stock ordering.
 */
    .equ RUNTIME_EVENT_WAZA_SICK,          123
    .equ RUNTIME_EVAR_SICKID,              33
    .equ RUNTIME_EVAR_SICKCONT,            34
    .equ RUNTIME_EVAR_CHANCE,              42
