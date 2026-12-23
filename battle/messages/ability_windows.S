/*
 * Ability presentation completion.
 *
 * The cumulative Ability handlers below this terminal layer correctly queue
 * their mechanics, but several of their shared HandEx constructors are also
 * used by moves and therefore deliberately omit the Ability bit.  Rewriting
 * those shared constructors would make moves such as Order Up and Aura Wheel
 * display false Ability windows.  Instead, this dispatcher mirrors only the
 * successful trigger predicates and brackets the existing handler call with
 * TOKWIN_IN/TOKWIN_OUT.  The lower handler remains the single owner of all
 * battle-state changes.
 *
 * Quick Draw and the KO counters are the exceptions: their trigger helpers
 * mutate RNG or per-factor state, so those paths are executed exactly once
 * here rather than being probed and delegated.
 */
    .section .text.runtime_ability_windows, "ax", %progbits
    .balign 4

.global runtime_ability_window_dispatch
.type runtime_ability_window_dispatch, %function
runtime_ability_window_dispatch:
    cmp     r7, #234
    beq     runtime_window_intrepid
    cmp     r7, #235
    beq     runtime_window_dauntless
    cmp     r7, #236
    beq     runtime_window_libero
    cmp     r7, #237
    beq     runtime_window_ball_fetch
    cmp     r7, #238
    beq     runtime_window_cotton_down
    cmp     r7, #240
    beq     runtime_window_mirror_armor
    cmp     r7, #250
    beq     runtime_window_mimicry
    cmp     r7, #253
    beq     runtime_window_perish_body
    cmp     r7, #254
    beq     runtime_window_wandering_spirit

    sub     ip, r7, #256
    cmp     ip, #0
    beq     runtime_window_entry_identity
    cmp     ip, #1
    beq     runtime_window_pastel_veil
    cmp     ip, #10
    beq     runtime_window_as_one
    cmp     ip, #11
    beq     runtime_window_as_one
    cmp     ip, #12
    beq     runtime_window_lingering_aroma
    cmp     ip, #14
    beq     runtime_window_thermal_exchange
    cmp     ip, #15
    beq     runtime_window_anger_shell
    cmp     ip, #16
    beq     runtime_window_purifying_salt
    cmp     ip, #18
    beq     runtime_window_wind_rider
    cmp     ip, #19
    beq     runtime_window_guard_dog
    cmp     ip, #21
    beq     runtime_window_wind_power
    cmp     ip, #23
    beq     runtime_window_commander
    cmp     ip, #24
    beq     runtime_window_electromorphosis
    cmp     ip, #28
    blo     runtime_post_hit_parent
    cmp     ip, #31
    bls     runtime_window_entry_identity
    cmp     ip, #34
    beq     runtime_window_opportunist
    cmp     ip, #37
    beq     runtime_window_supreme_overlord
    cmp     ip, #38
    beq     runtime_window_costar
    cmp     ip, #39
    beq     runtime_window_toxic_debris
    cmp     ip, #44
    beq     runtime_window_minds_eye
    cmp     ip, #50
    beq     runtime_window_supersweet_syrup
    cmp     ip, #58
    beq     runtime_window_spicy_spray
    cmp     ip, #59
    beq     runtime_window_eelevate
    b       runtime_post_hit_parent

/*
 * Queue a single ordinary Ability window around the unmodified cumulative
 * handler, then return its dispatcher result through the current terminal
 * dispatcher's frame.
 */
runtime_ability_window_delegate:
    mov     r0, r5
    mov     r1, #HANDEX_TOKWIN_IN
    mov     r2, r8
    bl      RUN_BATTLE_EFFECT
    mov     r0, r4
    mov     r1, r5
    mov     r2, r6
    bl      expanded_ability_event_dispatch
    mov     r9, r0
    mov     r0, r5
    mov     r1, #HANDEX_TOKWIN_OUT
    mov     r2, r8
    bl      RUN_BATTLE_EFFECT
    mov     r0, r9
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, r8, r9, r10, r11, pc}

runtime_window_intrepid:
    cmp     r6, #REM_EVENT_MEMBER_IN
    bne     runtime_post_hit_parent
    bl      event_battler_is_ability_holder
    cmp     r0, #0
    beq     runtime_post_hit_parent
    mov     r0, r5
    mov     r1, r8
    mov     r2, #REM_PERM_INTREPID_USED
    bl      expanded_ability_once_per_battle_is_set
    cmp     r0, #0
    beq     runtime_ability_window_delegate
    b       runtime_post_hit_parent

runtime_window_dauntless:
    cmp     r6, #REM_EVENT_MEMBER_IN
    bne     runtime_post_hit_parent
    bl      event_battler_is_ability_holder
    cmp     r0, #0
    beq     runtime_post_hit_parent
    mov     r0, r5
    mov     r1, r8
    mov     r2, #REM_PERM_DAUNTLESS_USED
    bl      expanded_ability_once_per_battle_is_set
    cmp     r0, #0
    beq     runtime_ability_window_delegate
    b       runtime_post_hit_parent

runtime_window_libero:
    cmp     r6, #REM_EVENT_WAZA_EXE_DECIDE
    bne     runtime_post_hit_parent
    ldr     r0, [r4, #0x1c]
    cmp     r0, #0
    bne     runtime_post_hit_parent
    bl      attacker_is_ability_holder
    cmp     r0, #0
    beq     runtime_post_hit_parent
    mov     r0, #REM_EVAR_WAZA_TYPE
    bl      READ_EVENT_FIELD
    cmp     r0, #REM_TYPE_NULL
    blo     runtime_ability_window_delegate
    b       runtime_post_hit_parent

runtime_window_ball_fetch:
    cmp     r6, #REM_EVENT_TURN_END
    bne     runtime_post_hit_parent
    ldr     r9, [r4, #0x20]
    cmp     r9, #0
    beq     runtime_post_hit_parent
    mov     r0, r5
    mov     r1, r8
    bl      LOOK_UP_BATTLER
    ldrh    r0, [r0, #FINAL_BPP_ITEM]
    cmp     r0, #0
    bne     runtime_post_hit_parent
    mov     r0, r5
    mov     r1, r8
    mov     r2, #REM_PERM_BALL_FETCH_USED
    bl      expanded_ability_once_per_battle_is_set
    cmp     r0, #0
    beq     runtime_ability_window_delegate
    b       runtime_post_hit_parent

runtime_window_cotton_down:
    cmp     r6, #REM_EVENT_WAZA_DMG_REACTION
    bne     runtime_post_hit_parent
    bl      expanded_ability_real_hit_on_owner
    cmp     r0, #0
    bne     runtime_ability_window_delegate
    b       runtime_post_hit_parent

runtime_window_mirror_armor:
    cmp     r6, #REM_EVENT_RANKEFF_LAST_CHECK
    bne     runtime_post_hit_parent
    mov     r0, #REM_EVAR_POKEID
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     runtime_post_hit_parent
    mov     r0, #REM_EVAR_ATK
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    beq     runtime_post_hit_parent
    cmp     r0, #24
    bhs     runtime_post_hit_parent
    mov     r0, #REM_EVAR_VOLUME
    bl      READ_EVENT_FIELD
    cmp     r0, #0
    blt     runtime_ability_window_delegate
    b       runtime_post_hit_parent

runtime_window_mimicry:
    cmp     r6, #REM_EVENT_MEMBER_IN
    beq     runtime_window_mimicry_entry
    cmp     r6, #REM_EVENT_CHANGE_GROUND_AFTER
    beq     runtime_ability_window_delegate
    b       runtime_post_hit_parent
runtime_window_mimicry_entry:
    bl      event_battler_is_ability_holder
    cmp     r0, #0
    beq     runtime_post_hit_parent
    mov     r0, r5
    bl      READ_TERRAIN
    cmp     r0, #REM_GROUND_NONE
    bne     runtime_ability_window_delegate
    b       runtime_post_hit_parent

runtime_window_perish_body:
    cmp     r6, #REM_EVENT_WAZA_DMG_REACTION
    bne     runtime_post_hit_parent
    bl      expanded_ability_real_contact_hit_on_owner
    cmp     r0, #0
    bne     runtime_ability_window_delegate
    b       runtime_post_hit_parent

runtime_window_wandering_spirit:
    cmp     r6, #REM_EVENT_WAZA_DMG_REACTION
    bne     runtime_post_hit_parent
    bl      expanded_ability_real_contact_hit_on_owner
    cmp     r0, #0
    beq     runtime_post_hit_parent
    mov     r0, #REM_EVAR_ATK
    bl      READ_EVENT_FIELD
    mov     r9, r0
    mov     r0, r5
    mov     r1, r9
    bl      LOOK_UP_BATTLER
    mov     r1, #REM_BPP_ABILITY
    bl      READ_BATTLER_FIELD
    bl      can_replace_ability
    cmp     r0, #0
    bne     runtime_ability_window_delegate
    b       runtime_post_hit_parent

runtime_window_entry_identity:
    cmp     r6, #REM_EVENT_MEMBER_IN
    beq     runtime_window_entry_identity_owner
    cmp     r6, #REM_EVENT_CHANGE_ABILITY_AFTER
    bne     runtime_post_hit_parent
runtime_window_entry_identity_owner:
    bl      event_battler_is_ability_holder
    cmp     r0, #0
    bne     runtime_ability_window_delegate
    b       runtime_post_hit_parent

runtime_window_pastel_veil:
    cmp     r6, #REM_EVENT_ADDSICK_CHECKFAIL
    bne     runtime_post_hit_parent
    mov     r0, #REM_EVAR_DEF
    bl      READ_EVENT_FIELD
    mov     r9, r0
    ldr     r0, [r5, #4]
    mov     r1, r8
    mov     r2, r9
    bl      ARE_ALLIES
    cmp     r0, #0
    beq     runtime_post_hit_parent
    mov     r0, #REM_EVAR_SICKID
    bl      READ_EVENT_FIELD
    cmp     r0, #REM_SICK_POISON
    beq     runtime_ability_window_delegate
    b       runtime_post_hit_parent

runtime_window_as_one:
    cmp     r6, #REM_EVENT_MEMBER_IN
    beq     runtime_window_as_one_entry
    cmp     r6, #REM_EVENT_CHANGE_ABILITY_AFTER
    beq     runtime_window_as_one_entry
    cmp     r6, #REM_EVENT_DAMAGEPROC_END_HIT_REAL
    bne     runtime_post_hit_parent
    bl      expanded_ability_owner_scored_ko
    cmp     r0, #0
    beq     runtime_post_hit_suppress
    mov     r0, r5
    mov     r1, #HANDEX_TOKWIN_IN
    mov     r2, r8
    bl      RUN_BATTLE_EFFECT
    mov     r3, #1
    ldr     ip, =267
    cmp     r7, ip
    moveq   r3, #3
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    bl      queue_stat_change
    mov     r0, r5
    mov     r1, #HANDEX_TOKWIN_OUT
    mov     r2, r8
    bl      RUN_BATTLE_EFFECT
    b       runtime_post_hit_suppress
runtime_window_as_one_entry:
    bl      event_battler_is_ability_holder
    cmp     r0, #0
    bne     runtime_ability_window_delegate
    b       runtime_post_hit_parent

runtime_window_lingering_aroma:
    cmp     r6, #REM_EVENT_WAZA_DMG_REACTION
    bne     runtime_post_hit_parent
    bl      expanded_ability_real_contact_hit_on_owner
    cmp     r0, #0
    beq     runtime_post_hit_parent
    mov     r0, #REM_EVAR_ATK
    bl      READ_EVENT_FIELD
    mov     r9, r0
    cmp     r9, r8
    beq     runtime_post_hit_parent
    mov     r0, r5
    mov     r1, r9
    bl      LOOK_UP_BATTLER
    mov     r1, #REM_BPP_ABILITY
    bl      READ_BATTLER_FIELD
    bl      can_replace_ability
    cmp     r0, #0
    bne     runtime_ability_window_delegate
    b       runtime_post_hit_parent

runtime_window_thermal_exchange:
    cmp     r6, #REM_EVENT_ADDSICK_CHECKFAIL
    beq     runtime_window_thermal_burn
    cmp     r6, #REM_EVENT_WAZA_DMG_REACTION
    bne     runtime_post_hit_parent
    bl      expanded_ability_real_hit_on_owner
    cmp     r0, #0
    beq     runtime_post_hit_parent
    mov     r0, #REM_EVAR_WAZA_TYPE
    bl      READ_EVENT_FIELD
    cmp     r0, #REM_TYPE_FIRE
    beq     runtime_ability_window_delegate
    b       runtime_post_hit_parent
runtime_window_thermal_burn:
    mov     r0, #REM_EVAR_DEF
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     runtime_post_hit_parent
    mov     r0, #REM_EVAR_SICKID
    bl      READ_EVENT_FIELD
    cmp     r0, #REM_SICK_BURN
    beq     runtime_ability_window_delegate
    b       runtime_post_hit_parent

runtime_window_anger_shell:
    cmp     r6, #REM_EVENT_WAZA_DMG_REACTION
    bne     runtime_post_hit_parent
    bl      expanded_ability_real_hit_on_owner
    cmp     r0, #0
    beq     runtime_post_hit_parent
    ldr     r0, [r4, #0x1c]
    cmp     r0, #0
    beq     runtime_post_hit_parent
    mov     r0, r5
    mov     r1, r8
    bl      LOOK_UP_BATTLER
    mov     r9, r0
    mov     r1, #REM_BPP_HP
    bl      READ_BATTLER_FIELD
    mov     r10, r0
    mov     r0, r9
    mov     r1, #2
    bl      DIVIDE_MAX_HP
    cmp     r10, r0
    bls     runtime_ability_window_delegate
    b       runtime_post_hit_parent

runtime_window_purifying_salt:
    cmp     r6, #REM_EVENT_ADDSICK_CHECKFAIL
    beq     1f
    cmp     r6, #REM_EVENT_DEFENDER_GUARD
    bne     runtime_post_hit_parent
    mov     r0, #REM_EVAR_DEF
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     runtime_post_hit_parent
    mov     r0, #REM_EVAR_WAZA_TYPE
    bl      READ_EVENT_FIELD
    cmp     r0, #REM_TYPE_GHOST
    beq     runtime_ability_window_delegate
    b       runtime_post_hit_parent
1:
    mov     r0, #REM_EVAR_DEF
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     runtime_post_hit_parent
    mov     r0, #REM_EVAR_SICKID
    bl      READ_EVENT_FIELD
    cmp     r0, #REM_SICK_PARALYSIS
    blo     runtime_post_hit_parent
    cmp     r0, #REM_SICK_POISON
    bls     runtime_ability_window_delegate
    b       runtime_post_hit_parent

runtime_window_wind_rider:
    cmp     r6, #REM_EVENT_NOEFFECT_ABILITY
    beq     runtime_window_wind_rider_move
    cmp     r6, #REM_EVENT_CHECK_SIDEEFF_PARAM
    bne     runtime_post_hit_parent
    mov     r0, #REM_EVAR_SIDE_EFFECT
    bl      READ_EVENT_FIELD
    cmp     r0, #REM_SIDE_TAILWIND
    bne     runtime_post_hit_parent
    mov     r0, #REM_EVAR_SIDE
    bl      READ_EVENT_FIELD
    mov     r9, r0
    mov     r0, r8
    bl      FIND_BATTLER_TRAINER
    and     r0, r0, #1
    cmp     r0, r9
    beq     runtime_ability_window_delegate
    b       runtime_post_hit_parent
runtime_window_wind_rider_move:
    mov     r0, #REM_EVAR_DEF
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     runtime_post_hit_parent
    bl      expanded_ability_current_move_is_wind
    cmp     r0, #0
    bne     runtime_ability_window_delegate
    b       runtime_post_hit_parent

runtime_window_guard_dog:
    cmp     r6, #REM_EVENT_CHECK_PUSHOUT
    beq     runtime_window_guard_dog_pushout
    cmp     r6, #REM_EVENT_RANKEFF_LAST_CHECK
    bne     runtime_post_hit_parent
    mov     r0, #REM_EVAR_POKEID
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     runtime_post_hit_parent
    mov     r0, #REM_EVAR_RANK_CAUSE
    bl      READ_EVENT_FIELD
    cmp     r0, #1
    bne     runtime_post_hit_parent
    mov     r0, #REM_EVAR_VOLUME
    bl      READ_EVENT_FIELD
    cmp     r0, #0
    blt     runtime_ability_window_delegate
    b       runtime_post_hit_parent
runtime_window_guard_dog_pushout:
    mov     r0, #REM_EVAR_DEF
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    beq     runtime_ability_window_delegate
    b       runtime_post_hit_parent

runtime_window_wind_power:
    cmp     r6, #REM_EVENT_WAZA_DMG_REACTION
    bne     runtime_post_hit_parent
    bl      expanded_ability_real_hit_on_owner
    cmp     r0, #0
    beq     runtime_post_hit_parent
    bl      expanded_ability_current_move_is_wind
    cmp     r0, #0
    bne     runtime_ability_window_delegate
    b       runtime_post_hit_parent

runtime_window_commander:
    cmp     r6, #REM_EVENT_MEMBER_IN
    bne     runtime_post_hit_parent
    ldr     r0, [r4, #0x1c]
    cmp     r0, #0
    bne     runtime_post_hit_parent
    mov     r0, r5
    mov     r1, r8
    bl      find_active_battler
    cmp     r0, #0
    beq     runtime_post_hit_parent
    ldrh    r0, [r0, #FINAL_BPP_SPECIES]
    ldr     ip, =978
    cmp     r0, ip
    bne     runtime_post_hit_parent
    mov     r9, #0
runtime_window_commander_scan:
    cmp     r9, #24
    bhs     runtime_post_hit_parent
    cmp     r9, r8
    beq     runtime_window_commander_next
    mov     r0, r5
    mov     r1, r9
    bl      find_active_battler
    cmp     r0, #0
    beq     runtime_window_commander_next
    ldrh    r0, [r0, #FINAL_BPP_SPECIES]
    ldr     ip, =977
    cmp     r0, ip
    bne     runtime_window_commander_next
    ldr     r0, [r5, #4]
    mov     r1, r8
    mov     r2, r9
    bl      ARE_ALLIES
    cmp     r0, #0
    beq     runtime_window_commander_next
    mov     r0, r9
    mov     r1, r4
    bl      expanded_ability_commander_dondozo_claimed
    cmp     r0, #0
    beq     runtime_ability_window_delegate
runtime_window_commander_next:
    add     r9, r9, #1
    b       runtime_window_commander_scan

runtime_window_electromorphosis:
    cmp     r6, #REM_EVENT_WAZA_DMG_REACTION
    bne     runtime_post_hit_parent
    bl      expanded_ability_real_hit_on_owner
    cmp     r0, #0
    bne     runtime_ability_window_delegate
    b       runtime_post_hit_parent

runtime_window_opportunist:
    cmp     r6, #REM_EVENT_RANKEFF_FIXED
    bne     runtime_post_hit_parent
    mov     r0, #REM_EVAR_POKEID
    bl      READ_EVENT_FIELD
    mov     r9, r0
    cmp     r9, r8
    beq     runtime_post_hit_parent
    ldr     r0, [r5, #4]
    mov     r1, r8
    mov     r2, r9
    bl      ARE_ALLIES
    cmp     r0, #0
    bne     runtime_post_hit_parent
    mov     r0, #REM_EVAR_VOLUME
    bl      READ_EVENT_FIELD
    cmp     r0, #0
    ble     runtime_post_hit_parent
    mov     r0, #REM_EVAR_STATUS_TYPE
    bl      READ_EVENT_FIELD
    cmp     r0, #1
    blo     runtime_post_hit_parent
    cmp     r0, #7
    bls     runtime_ability_window_delegate
    b       runtime_post_hit_parent

runtime_window_supreme_overlord:
    cmp     r6, #REM_EVENT_MEMBER_IN
    beq     runtime_window_supreme_entry
    cmp     r6, #REM_EVENT_CHANGE_ABILITY_AFTER
    bne     runtime_post_hit_parent
runtime_window_supreme_entry:
    bl      event_battler_is_ability_holder
    cmp     r0, #0
    beq     runtime_post_hit_parent
    mov     r0, r5
    mov     r1, r8
    bl      expanded_ability_count_fainted_allies
    cmp     r0, #0
    bne     runtime_ability_window_delegate
    b       runtime_post_hit_parent

runtime_window_costar:
    cmp     r6, #REM_EVENT_MEMBER_IN
    bne     runtime_post_hit_parent
    bl      event_battler_is_ability_holder
    cmp     r0, #0
    beq     runtime_post_hit_parent
    mov     r9, #0
runtime_window_costar_scan:
    cmp     r9, #24
    bhs     runtime_post_hit_parent
    cmp     r9, r8
    beq     runtime_window_costar_next
    mov     r0, r5
    mov     r1, r9
    bl      find_active_battler
    cmp     r0, #0
    beq     runtime_window_costar_next
    ldr     r0, [r5, #4]
    mov     r1, r8
    mov     r2, r9
    bl      ARE_ALLIES
    cmp     r0, #0
    bne     runtime_ability_window_delegate
runtime_window_costar_next:
    add     r9, r9, #1
    b       runtime_window_costar_scan

runtime_window_toxic_debris:
    cmp     r6, #REM_EVENT_WAZA_DMG_REACTION
    bne     runtime_post_hit_parent
    bl      expanded_ability_real_hit_on_owner
    cmp     r0, #0
    beq     runtime_post_hit_parent
    mov     r0, #REM_EVAR_DAMAGE_TYPE
    bl      READ_EVENT_FIELD
    cmp     r0, #REM_DMG_PHYSICAL
    beq     runtime_ability_window_delegate
    b       runtime_post_hit_parent

runtime_window_minds_eye:
    cmp     r6, #REM_EVENT_RANKEFF_LAST_CHECK
    bne     runtime_post_hit_parent
    mov     r0, #REM_EVAR_POKEID
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     runtime_post_hit_parent
    mov     r0, #REM_EVAR_STATUS_TYPE
    bl      READ_EVENT_FIELD
    cmp     r0, #6
    bne     runtime_post_hit_parent
    mov     r0, #REM_EVAR_VOLUME
    bl      READ_EVENT_FIELD
    cmp     r0, #0
    blt     runtime_ability_window_delegate
    b       runtime_post_hit_parent

runtime_window_supersweet_syrup:
    cmp     r6, #REM_EVENT_MEMBER_IN
    beq     runtime_window_supersweet_entry
    cmp     r6, #REM_EVENT_CHANGE_ABILITY_AFTER
    bne     runtime_post_hit_parent
runtime_window_supersweet_entry:
    bl      event_battler_is_ability_holder
    cmp     r0, #0
    beq     runtime_post_hit_parent
    mov     r0, r5
    mov     r1, r8
    mov     r2, #REM_PERM_SUPERSWEET_USED
    bl      expanded_ability_once_per_battle_is_set
    cmp     r0, #0
    beq     runtime_ability_window_delegate
    b       runtime_post_hit_parent

runtime_window_spicy_spray:
    cmp     r6, #REM_EVENT_WAZA_DMG_REACTION
    bne     runtime_post_hit_parent
    bl      expanded_ability_real_hit_on_owner
    cmp     r0, #0
    beq     runtime_post_hit_parent
    mov     r0, #REM_EVAR_ATK
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     runtime_ability_window_delegate
    b       runtime_post_hit_parent

runtime_window_eelevate:
    cmp     r6, #REM_EVENT_WAZA_NOEFF_BY_FLYING
    beq     runtime_window_eelevate_ground
    cmp     r6, #REM_EVENT_DAMAGEPROC_END_HIT_REAL
    bne     runtime_post_hit_parent
    bl      expanded_ability_owner_scored_ko
    cmp     r0, #0
    beq     runtime_post_hit_suppress
    mov     r0, r5
    mov     r1, #HANDEX_TOKWIN_IN
    mov     r2, r8
    bl      RUN_BATTLE_EFFECT
    mov     r0, r5
    mov     r1, r8
    bl      expanded_ability_highest_stat
    mov     r3, r0
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    bl      queue_stat_change
    mov     r0, r5
    mov     r1, #HANDEX_TOKWIN_OUT
    mov     r2, r8
    bl      RUN_BATTLE_EFFECT
    b       runtime_post_hit_suppress
runtime_window_eelevate_ground:
    mov     r0, #REM_EVAR_DEF
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    beq     runtime_ability_window_delegate
    b       runtime_post_hit_parent
