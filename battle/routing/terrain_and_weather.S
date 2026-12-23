/*
 * Cumulative move batch 5 additions.
 *
 * Accepted batch-4 code remains frozen at its original addresses.  The new
 * presentation and registration selectors handle only this batch and fall
 * through to the accepted cumulative selectors.  A guarded factor-dispatch
 * hook supplies terrain/weather and combined effects while preserving every
 * ordinary stock factor.
 */


.equ EVENT_GET_WAZA_PRI, 17
.equ EVENT_WAZA_EXECUTE_CHECK_3RD, 37
.equ EVENT_WAZA_PARAM, 45
.equ EVENT_WAZA_POWER, 71
.equ EVENT_DAMAGEPROC_END_HIT_L1, 159
.equ EVENT_CHECK_TAMETURN_SKIP, 178
.equ EVENT_TAME_START, 179
.equ EVENT_TAME_START_FIXED, 180
.equ EVENT_TAME_SKIP, 181
.equ EVENT_FIELD_EFFECT_CALL, 189
.equ EVENT_UNCATEGORIZE_WAZA, 191

.equ EVAR_POKEID, 2
.equ EVAR_POKEID_ATK, 3
.equ EVAR_POKEID_DEF, 4
.equ EVAR_TARGET_POKECNT, 5
.equ EVAR_POKEID_TARGET1, 6
.equ EVAR_WAZAID, 18
.equ EVAR_WAZA_TYPE, 25
.equ EVAR_WAZA_PRI, 28
.equ EVAR_TARGET_TYPE, 31
.equ EVAR_FAIL_CAUSE, 38
.equ EVAR_WAZA_POWER_RATIO, 53
.equ EVAR_GEN_FLAG, 87

.equ GROUND_NONE, 0
.equ GROUND_GRASS, 1
.equ GROUND_MIST, 2
.equ GROUND_ELECTRIC, 3
.equ GROUND_PSYCHIC, 4

.equ TYPE_GRASS, 11
.equ TYPE_ELECTRIC, 12
.equ TYPE_PSYCHIC, 13
.equ TYPE_FAIRY, 17

.equ TARGET_ENEMY_ALL, 5
.equ FAIL_CAUSE_OTHER, 35
.equ WEATHER_HAIL, 3

.equ HANDEX_CURE_SICK, 10
.equ HANDEX_RANK_EFFECT, 13
.equ HANDEX_CHANGE_TYPE, 21
.equ HANDEX_CHANGE_WEATHER, 33
.equ WAZASICK_EX_POKEFULL, 42
.equ RANKEFF_DEFENSE, 2
.equ RANKEFF_SP_ATTACK, 3
.equ RANKEFF_AGILITY, 5

.macro NEW_HANDLER_ALIAS move_id, donor_id
    ldr     ip, =\move_id
    cmp     r5, ip
    ldreq   ip, =\donor_id
    beq     8f
.endm

.macro DISPATCH_ID move_id, destination
    ldr     ip, =\move_id
    cmp     r7, ip
    beq     \destination
.endm

.section .text.terrain_alias, "ax", %progbits
.global terrain_move_animation_alias
.type terrain_move_animation_alias, %function
terrain_move_animation_alias:
    MOVE_ALIAS 750, 487
    MOVE_ALIAS 796, 430
    MOVE_ALIAS 797, 94
    MOVE_ALIAS 798, 360
    MOVE_ALIAS 799, 331
    MOVE_ALIAS 800, 408
    MOVE_ALIAS 802, 153
    MOVE_ALIAS 803, 348
    MOVE_ALIAS 804, 85
    MOVE_ALIAS 805, 311
    MOVE_ALIAS 816, 312
    MOVE_ALIAS 826, 94
    MOVE_ALIAS 835, 720
    MOVE_ALIAS 861, 229
    MOVE_ALIAS 875, 427
    MOVE_ALIAS 876, 503
    MOVE_ALIAS 881, 258
    MOVE_ALIAS 883, 258
    MOVE_ALIAS 894, 368
    MOVE_ALIAS 905, 76

    /* The accepted cumulative selector performs the displaced instruction. */
    b       power_move_animation_alias
    .ltorg
.size terrain_move_animation_alias, . - terrain_move_animation_alias

.section .text.terrain_handler_alias, "ax", %progbits
.global terrain_move_handler_alias
.type terrain_move_handler_alias, %function
terrain_move_handler_alias:
    /*
     * Dummy Soak registration: the guarded dispatcher replaces all of its
     * effects while retaining a canonical factor for the new move.
     */
    NEW_HANDLER_ALIAS 750, 487
    NEW_HANDLER_ALIAS 797, 487
    NEW_HANDLER_ALIAS 799, 487
    NEW_HANDLER_ALIAS 803, 487
    NEW_HANDLER_ALIAS 804, 487
    NEW_HANDLER_ALIAS 805, 487
    NEW_HANDLER_ALIAS 816, 487
    NEW_HANDLER_ALIAS 826, 487
    NEW_HANDLER_ALIAS 875, 487
    NEW_HANDLER_ALIAS 876, 487
    NEW_HANDLER_ALIAS 883, 487

    /* Exact stock-family routes. */
    NEW_HANDLER_ALIAS 796, 720
    NEW_HANDLER_ALIAS 835, 720
    NEW_HANDLER_ALIAS 798, 727
    NEW_HANDLER_ALIAS 861, 727
    NEW_HANDLER_ALIAS 800, 76
    NEW_HANDLER_ALIAS 905, 76
    NEW_HANDLER_ALIAS 802, 153
    NEW_HANDLER_ALIAS 881, 575
    NEW_HANDLER_ALIAS 894, 368

    /* No batch-5 match: preserve the accepted cumulative lookup. */
    b       power_move_handler_alias
8:
    cmp     r1, ip
    b       MOVE_HANDLER_LOOKUP_CONTINUE
    .ltorg
.size terrain_move_handler_alias, . - terrain_move_handler_alias

.section .text.terrain_event_entry, "ax", %progbits
.global terrain_event_factor_entry
.type terrain_event_factor_entry, %function
terrain_event_factor_entry:
    /*
     * At the stock factor dispatcher, r7 is the factor, r1 is the event, and
     * the battle state pointer is the caller's [sp,#12].  Keep the nested call
     * eight-byte aligned and preserve all displaced live registers.
     */
    push    {r0, r1, r2, r3, lr}
    sub     sp, sp, #4
    mov     r0, r7
    ldr     r1, [sp, #36]
    ldr     r2, [sp, #8]
    bl      terrain_event_dispatch
    mov     ip, r0
    add     sp, sp, #4
    pop     {r0, r1, r2, r3, lr}

    cmp     ip, #0
    beq     EVENT_FACTOR_EXIT

    /* Restore the stock flags value and displaced table load. */
    ldr     r0, [r7, #0x18]
    ldr     r8, [r7, #0x08]
    b       EVENT_FACTOR_CONTINUE
.size terrain_event_factor_entry, . - terrain_event_factor_entry

.section .text.terrain_dispatch, "ax", %progbits
.global terrain_event_dispatch
.type terrain_event_dispatch, %function
terrain_event_dispatch:
    push    {r4, r5, r6, r7, r8, r9, r10, r11, lr}
    sub     sp, sp, #4
    mov     r4, r0                  /* factor */
    mov     r5, r1                  /* battle state */
    mov     r6, r2                  /* event */

    ldrb    r0, [r4, #0x10]
    cmp     r0, #0                  /* FACTOR_TYPE_WAZA */
    bne     field_move_allow
    ldrh    r7, [r4, #0x38]        /* canonical move sub-ID */
    ldrb    r8, [r4, #0x3a]        /* dependent attacker ID */

    DISPATCH_ID 750, field_move_magic_powder
    DISPATCH_ID 796, field_move_allow
    DISPATCH_ID 797, field_move_expanding_force
    DISPATCH_ID 798, field_move_steel_roller
    DISPATCH_ID 799, field_move_scale_shot
    DISPATCH_ID 800, field_move_charge_move
    DISPATCH_ID 802, field_move_misty_explosion
    DISPATCH_ID 803, field_move_grassy_glide
    DISPATCH_ID 804, field_move_rising_voltage
    DISPATCH_ID 805, field_move_terrain_pulse
    DISPATCH_ID 816, field_move_jungle_healing
    DISPATCH_ID 826, field_move_eerie_spell
    DISPATCH_ID 835, field_move_allow
    DISPATCH_ID 861, field_move_allow
    DISPATCH_ID 875, field_move_psyblade
    DISPATCH_ID 876, field_move_hydro_steam
    DISPATCH_ID 881, field_move_chilly_reception
    DISPATCH_ID 883, field_move_snowscape
    DISPATCH_ID 894, field_move_allow
    DISPATCH_ID 905, field_move_charge_move
    b       field_move_allow
