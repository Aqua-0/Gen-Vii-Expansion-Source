/*
 * Cumulative Ability batch 5.
 *
 * The accepted move-batch-6 image remains frozen at its original addresses.
 * This layer adds ten post-Gen-VII Abilities while reusing native event,
 * HandEx, move-flag, friendship, redirection, protection, weather, side-screen,
 * status, and rank-reset machinery.
 */



.equ EVAR_POKEID, 2
.equ EVAR_POKEID_ATK, 3
.equ EVAR_POKEID_DEF, 4
.equ EVAR_WAZAID, 18
.equ EVAR_WAZA_TYPE, 25
.equ EVAR_MIGAWARI_FLAG, 75

.equ BPP_EFFECTIVE_ABILITY, 17
.equ WAZA_FLAG_CONTACT, 0
.equ WAZA_FLAG_SOUND, 8
.equ WAZASICK_DOKU, 5

.equ HANDEX_TOKWIN_IN, 1
.equ HANDEX_TOKWIN_OUT, 2
.equ HANDEX_MESSAGE, 3
.equ HANDEX_CURE_SICK, 10
.equ HANDEX_RESET_RANK, 15
.equ HANDEX_SIDEEFF_REMOVE, 29
.equ HANDEX_CHANGE_WEATHER, 33

.equ BTL_STRTYPE_SET, 2
.equ BTL_STRID_SET_NO_EFFECT, 0x118
.equ BTL_MULTI_SIDE_ALL, 5
.equ BTL_EXPOS_AREA_FRIENDS, 4
.equ BTL_WEATHER_SAND, 4
.equ BTL_WEATHER_TURN_DEFAULT, 5

.section .text.entry_ability_dispatch, "ax", %progbits
.global entry_ability_ability_dispatch
.type entry_ability_ability_dispatch, %function
entry_ability_ability_dispatch:
    /* Displaced stock lookup, retained before checking multi-donor aliases. */
    ldrb    r0, [r8, r4, lsl #3]
    sub     r1, r5, #0x100

    /* Punk Rock (244) receives attacker and defender event tables. */
    cmp     r5, #244
    bne     1f
    cmp     r0, #200
    cmpne   r0, #169
    beq     ABILITY_DISPATCH_CONTINUE

    /* Sand Spit (245) -> Water Compaction's damage-reaction table. */
1:
    cmp     r5, #245
    cmpeq   r0, #195
    beq     ABILITY_DISPATCH_CONTINUE

    /* Power Spot (249) and Steely Spirit (252) -> Steelworker. */
    cmp     r5, #249
    cmpne   r5, #252
    cmpeq   r0, #200
    beq     ABILITY_DISPATCH_CONTINUE

    /* Screen Cleaner (251) -> Sand Stream's entry/change table. */
    cmp     r5, #251
    cmpeq   r0, #45
    beq     ABILITY_DISPATCH_CONTINUE

    /* Pastel Veil (257) receives entry/change and Sweet Veil tables. */
    cmp     r1, #1
    bne     2f
    cmp     r0, #45
    cmpne   r0, #175
    beq     ABILITY_DISPATCH_CONTINUE

    /* Curious Medicine (261) -> Sand Stream's entry/change table. */
2:
    cmp     r1, #5
    cmpeq   r0, #45
    beq     ABILITY_DISPATCH_CONTINUE

    /* Propeller Tail, Stalwart, and Unseen Fist use global guarded hooks. */
    b       donor_ability_dispatch
.size entry_ability_ability_dispatch, . - entry_ability_ability_dispatch
