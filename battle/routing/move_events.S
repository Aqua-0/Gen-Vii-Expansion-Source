/*
 * Cumulative remaining-move layer.
 *
 * This file deliberately leaves every accepted section at its frozen address.
 * The new dispatcher owns only post-batch-6 moves and Commander, and delegates
 * all unrelated factors to the accepted move-batch-6 dispatcher.
 *
 * A few mechanics are adapted to Gen VII's available battle model:
 *   - Dragon Darts always strikes the selected target twice.
 *   - Court Change swaps side-effect state between the two active sides and
 *     restarts finite durations.
 *   - Revival Blessing revives the first fainted ally in party order.
 *   - Tatsugiri remains present and targetable after Commander activates.
 *   - Tera moves use their ordinary non-Terastalized behavior.
 */



.equ FINAL_EVENT_ACTPROC_START,           1
.equ FINAL_EVENT_SKIP_AVOID_CHECK,        33
.equ FINAL_EVENT_EXEC_CHECK3,             37
.equ FINAL_EVENT_WAZA_PARAM,              45
.equ FINAL_EVENT_HIT_COUNT,               67
.equ FINAL_EVENT_POWER_BASE,              70
.equ FINAL_EVENT_WAZA_POWER,              71
.equ FINAL_EVENT_ATK_POWER,               74
.equ FINAL_EVENT_DEF_GUARD,               75
.equ FINAL_EVENT_REWRITE_AFFINITY,        80
.equ FINAL_EVENT_DAMAGE_END_HIT,          158
.equ FINAL_EVENT_DAMAGE_END_HIT_L1,       159
.equ FINAL_EVENT_MEMBER_IN,               109
.equ FINAL_EVENT_UNCATEGORIZE,            191
.equ FINAL_EVENT_PROTECT_SUCCESS,         196
.equ FINAL_EVENT_TURN_END,                216

.equ FINAL_EVAR_POKEID,                   2
.equ FINAL_EVAR_ATK,                      3
.equ FINAL_EVAR_DEF,                      4
.equ FINAL_EVAR_TARGET_COUNT,             5
.equ FINAL_EVAR_TARGET1,                  6
.equ FINAL_EVAR_WAZAID,                   18
.equ FINAL_EVAR_WAZA_TYPE,                25
.equ FINAL_EVAR_WAZA_PRIORITY,            28
.equ FINAL_EVAR_BASE_POWER,               52
.equ FINAL_EVAR_POWER,                    55
.equ FINAL_EVAR_RATIO,                    57
.equ FINAL_EVAR_TYPE_AFFINITY,            61
.equ FINAL_EVAR_FAIL_CAUSE,               38
.equ FINAL_EVAR_HIT_MAX,                  45
.equ FINAL_EVAR_HIT_CURRENT,              46
.equ FINAL_EVAR_GEN_FLAG,                 87
.equ FINAL_EVAR_CONTACT,                  97

.equ FINAL_FAIL_OTHER,                    35
.equ FINAL_FACTOR_MOVE,                   0
.equ FINAL_FACTOR_ABILITY,                4

.equ FINAL_HANDEX_DAMAGE,                 6
.equ FINAL_HANDEX_SHIFT_HP,               7
.equ FINAL_HANDEX_ADD_SICK,               11
.equ FINAL_HANDEX_RANK,                   13
.equ FINAL_HANDEX_SET_RANK,               14
.equ FINAL_HANDEX_CHANGE_TYPE,            21
.equ FINAL_HANDEX_SIDE_ADD,               28
.equ FINAL_HANDEX_SIDE_REMOVE,            29
.equ FINAL_HANDEX_CHANGE_ABILITY,         35
.equ FINAL_HANDEX_SET_ITEM,               36
.equ FINAL_HANDEX_ITEM_SP,                38
.equ FINAL_HANDEX_RELIVE,                 48
.equ FINAL_BTL_STRTYPE_SET,               2
.equ FINAL_STRID_BIND_DAMAGE,             372
.equ FINAL_MOVE_SALT_CURE,                864
.equ FINAL_FACTOR_SALT_CURE_STATE,        0xf360
.equ FINAL_SIDE_SPIKES,                   6

.equ FINAL_BPP_ATK_RANK,                  1
.equ FINAL_BPP_DEF_RANK,                  2
.equ FINAL_BPP_SPATK_RANK,                3
.equ FINAL_BPP_SPDEF_RANK,                4
.equ FINAL_BPP_SPEED_RANK,                5
.equ FINAL_BPP_ACC_RANK,                  6
.equ FINAL_BPP_EVA_RANK,                  7
.equ FINAL_BPP_DEF_VALUE,                 9
.equ FINAL_BPP_HP,                        13
.equ FINAL_BPP_MAX_HP,                    14
.equ FINAL_BPP_ABILITY,                   16
.equ FINAL_BPP_ABILITY_EFFECTIVE,         17

.equ FINAL_TYPE_FIGHTING,                 1
.equ FINAL_TYPE_FIRE,                     9
.equ FINAL_TYPE_WATER,                    10
.equ FINAL_TYPE_GRASS,                    11
.equ FINAL_TYPE_ELECTRIC,                 12
.equ FINAL_TYPE_DRAGON,                   15
.equ FINAL_TYPE_STEEL,                    8
.equ FINAL_TYPE_DARK,                     16
.equ FINAL_TYPE_ROCK,                     5
.equ FINAL_TYPE_NULL,                     18

.equ FINAL_SICK_PARALYSIS,                1
.equ FINAL_SICK_SLEEP,                    2
.equ FINAL_SICK_BURN,                     4
.equ FINAL_SICK_POISON,                   5
.equ FINAL_SICK_CONFUSION,                6
.equ FINAL_SICK_TRAP,                     22

.equ FINAL_BPP_SPECIES,                   0x0c
.equ FINAL_BPP_ITEM,                      0x12
.equ FINAL_BPP_ID,                        0x19
.equ FINAL_BPP_FORM,                      0x239
.equ FINAL_BPP_CRIT_RANK,                 0x23b
.equ FINAL_BPP_CONSEC_COUNTER,            0x244
.equ FINAL_BPP_PREV_SELECTED,             0x24c

.equ FINAL_SIDE_EFFECT_COUNT,             19
.equ FINAL_SIDE_MANAGER_PTR,              0x330

.macro FINAL_DISPATCH move_id, label
    ldr     ip, =\move_id
    cmp     r7, ip
    beq     \label
.endm

.section .text.effect_move_alias, "ax", %progbits
.global effect_move_animation_alias
.type effect_move_animation_alias, %function
effect_move_animation_alias:
    MOVE_ALIAS 745, 352
    MOVE_ALIAS 746, 242
    MOVE_ALIAS 747, 254
    MOVE_ALIAS 748, 526
    MOVE_ALIAS 749, 317
    MOVE_ALIAS 751, 458
    MOVE_ALIAS 752, 278
    MOVE_ALIAS 753, 20
    MOVE_ALIAS 756, 433
    MOVE_ALIAS 775, 691
    MOVE_ALIAS 776, 280
    MOVE_ALIAS 783, 528
    MOVE_ALIAS 792, 596
    MOVE_ALIAS 801, 441
    MOVE_ALIAS 807, 257
    MOVE_ALIAS 808, 400
    MOVE_ALIAS 809, 282
    MOVE_ALIAS 810, 499
    MOVE_ALIAS 813, 167
    MOVE_ALIAS 827, 161
    MOVE_ALIAS 829, 379
    MOVE_ALIAS 851, 722
    MOVE_ALIAS 852, 596
    MOVE_ALIAS 854, 506
    MOVE_ALIAS 856, 406
    MOVE_ALIAS 860, 251
    MOVE_ALIAS 862, 407
    MOVE_ALIAS 863, 505
    MOVE_ALIAS 864, 479
    MOVE_ALIAS 866, 229
    MOVE_ALIAS 867, 272
    MOVE_ALIAS 868, 14
    MOVE_ALIAS 873, 37
    MOVE_ALIAS 880, 226
    MOVE_ALIAS 882, 229
    MOVE_ALIAS 889, 325
    MOVE_ALIAS 892, 528
    MOVE_ALIAS 903, 412
    MOVE_ALIAS 904, 348
    MOVE_ALIAS 906, 586
    MOVE_ALIAS 908, 596
    MOVE_ALIAS 913, 349
    MOVE_ALIAS 914, 161
    MOVE_ALIAS 915, 424
    MOVE_ALIAS 918, 389
    MOVE_ALIAS 920, 406
    b       damage_move_animation_alias
    .ltorg
.size effect_move_animation_alias, . - effect_move_animation_alias

.section .text.effect_handler_alias, "ax", %progbits
.global effect_move_handler_alias
.type effect_move_handler_alias, %function
effect_move_handler_alias:
    /* Custom-only factors use Soak's inert table and are fully suppressed. */
    NEW_HANDLER_ALIAS 746, 487
    NEW_HANDLER_ALIAS 747, 487
    NEW_HANDLER_ALIAS 748, 487
    NEW_HANDLER_ALIAS 749, 487
    NEW_HANDLER_ALIAS 752, 487
    NEW_HANDLER_ALIAS 753, 487
    NEW_HANDLER_ALIAS 756, 487
    NEW_HANDLER_ALIAS 775, 487
    NEW_HANDLER_ALIAS 776, 487
    NEW_HANDLER_ALIAS 783, 487
    NEW_HANDLER_ALIAS 807, 487
    NEW_HANDLER_ALIAS 808, 487
    NEW_HANDLER_ALIAS 809, 487
    NEW_HANDLER_ALIAS 810, 487
    NEW_HANDLER_ALIAS 827, 487
    NEW_HANDLER_ALIAS 854, 487
    NEW_HANDLER_ALIAS 856, 487
    NEW_HANDLER_ALIAS 862, 487
    NEW_HANDLER_ALIAS 863, 487
    NEW_HANDLER_ALIAS 864, 487
    NEW_HANDLER_ALIAS 867, 487
    NEW_HANDLER_ALIAS 868, 487
    NEW_HANDLER_ALIAS 882, 487
    NEW_HANDLER_ALIAS 889, 487
    NEW_HANDLER_ALIAS 892, 487
    NEW_HANDLER_ALIAS 903, 487
    NEW_HANDLER_ALIAS 904, 487
    NEW_HANDLER_ALIAS 913, 487
    NEW_HANDLER_ALIAS 914, 487
    NEW_HANDLER_ALIAS 915, 487
    NEW_HANDLER_ALIAS 920, 487

    /* GetKeyTiming The retail timing lookup families retained where they provide useful native behavior. */
    NEW_HANDLER_ALIAS 792, 596
    NEW_HANDLER_ALIAS 801, 722
    NEW_HANDLER_ALIAS 813, 167
    NEW_HANDLER_ALIAS 829, 379
    NEW_HANDLER_ALIAS 851, 722
    NEW_HANDLER_ALIAS 852, 596
    NEW_HANDLER_ALIAS 860, 167
    NEW_HANDLER_ALIAS 866, 229
    NEW_HANDLER_ALIAS 873, 280
    NEW_HANDLER_ALIAS 880, 226
    NEW_HANDLER_ALIAS 908, 596
    NEW_HANDLER_ALIAS 918, 389

    b       damage_move_handler_alias
8:
    cmp     r1, ip
    b       MOVE_HANDLER_LOOKUP_CONTINUE
    .ltorg
.size effect_move_handler_alias, . - effect_move_handler_alias

.section .text.effect_event_entry, "ax", %progbits
.global effect_event_factor_entry
.type effect_event_factor_entry, %function
effect_event_factor_entry:
    push    {r0, r1, r2, r3, lr}
    sub     sp, sp, #4
    mov     r0, r7
    ldr     r1, [sp, #36]
    ldr     r2, [sp, #8]
    bl      effect_event_dispatch
    mov     ip, r0
    add     sp, sp, #4
    pop     {r0, r1, r2, r3, lr}
    cmp     ip, #0
    beq     EVENT_FACTOR_EXIT
    cmp     ip, #2
    moveq   r1, #EVENT_UNCATEGORIZE_WAZA_NO_TARGET
    ldr     r0, [r7, #0x18]
    ldr     r8, [r7, #0x08]
    b       EVENT_FACTOR_CONTINUE
.size effect_event_factor_entry, . - effect_event_factor_entry

.section .text.effect_dispatch, "ax", %progbits
.global effect_event_dispatch
.type effect_event_dispatch, %function
effect_event_dispatch:
    push    {r4, r5, r6, r7, r8, r9, r10, r11, lr}
    sub     sp, sp, #4
    mov     r4, r0                  /* factor */
    mov     r5, r1                  /* battle state */
    mov     r6, r2                  /* event */
    ldrb    r0, [r4, #0x10]
    cmp     r0, #FINAL_FACTOR_ABILITY
    beq     effect_ability_factor
    cmp     r0, #FINAL_FACTOR_MOVE
    bne     effect_parent
    ldrh    r7, [r4, #0x38]
    ldrb    r8, [r4, #0x3a]

    FINAL_DISPATCH 746, effect_jaw_lock
    FINAL_DISPATCH 747, effect_stuff_cheeks
    FINAL_DISPATCH 748, effect_no_retreat
    FINAL_DISPATCH 749, effect_tar_shot
    FINAL_DISPATCH 752, effect_teatime
    FINAL_DISPATCH 753, effect_octolock
    FINAL_DISPATCH 756, effect_court_change
    FINAL_DISPATCH 775, effect_clangorous_soul
    FINAL_DISPATCH 776, effect_body_press
    FINAL_DISPATCH 783, effect_aura_wheel
    FINAL_DISPATCH 792, effect_protect_moves
    FINAL_DISPATCH 801, effect_shell_side_arm
    FINAL_DISPATCH 807, effect_burning_jealousy
    FINAL_DISPATCH 808, effect_lash_out
    FINAL_DISPATCH 809, effect_poltergeist
    FINAL_DISPATCH 810, effect_corrosive_gas
    FINAL_DISPATCH 813, effect_triple_axel
    FINAL_DISPATCH 827, effect_dire_claw
    FINAL_DISPATCH 829, allow_move_event
    FINAL_DISPATCH 845, effect_ceaseless_edge
    FINAL_DISPATCH 851, effect_shell_side_arm
    FINAL_DISPATCH 852, effect_protect_moves
    FINAL_DISPATCH 854, effect_last_respects
    FINAL_DISPATCH 856, effect_order_up
    FINAL_DISPATCH 860, effect_population_bomb
    FINAL_DISPATCH 862, effect_glaive_rush
    FINAL_DISPATCH 863, effect_revival_blessing
    FINAL_DISPATCH 864, effect_salt_cure
    FINAL_DISPATCH FINAL_FACTOR_SALT_CURE_STATE, effect_salt_cure_state
    FINAL_DISPATCH 866, allow_move_event
    FINAL_DISPATCH 867, effect_doodle
    FINAL_DISPATCH 868, effect_fillet_away
    FINAL_DISPATCH 873, effect_raging_bull
    FINAL_DISPATCH 880, effect_shed_tail
    FINAL_DISPATCH 882, effect_tidy_up
    FINAL_DISPATCH 889, effect_rage_fist
    FINAL_DISPATCH 892, effect_double_shock
    FINAL_DISPATCH 903, effect_syrup_bomb
    FINAL_DISPATCH 904, effect_ivy_cudgel
    FINAL_DISPATCH 908, effect_protect_moves
    FINAL_DISPATCH 913, effect_dragon_cheer
    FINAL_DISPATCH 914, effect_alluring_voice
    FINAL_DISPATCH 915, effect_temper_flare
    FINAL_DISPATCH 918, allow_move_event
    FINAL_DISPATCH 920, effect_nihil_light
    b       effect_parent
effect_dispatch_pool_jump:
    .ltorg

effect_ability_factor:
    ldrh    r7, [r4, #0x38]
    ldrb    r8, [r4, #0x3a]
    ldr     ip, =279
    cmp     r7, ip
    beq     effect_commander
    b       effect_parent

allow_move_event:
    mov     r0, #1
    b       effect_done

finish_move_event:
    mov     r0, #0
    b       effect_done
