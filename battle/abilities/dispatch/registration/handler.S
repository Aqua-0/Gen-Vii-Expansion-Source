/*
 * Cumulative post-USUM Ability layer.
 *
 * The retail Ability registrar returns after its first donor-table match.
 * That makes aliases unsuitable for Abilities which need more than one event
 * family (Punk Rock and Pastel Veil were the first visible examples).  This
 * layer gives every remaining Ability one synthetic factor with a complete
 * 1..216 event table.  The guarded event dispatcher hook below executes the
 * identity-aware implementation before the stock table walker can dereference
 * the intentionally-null table callbacks.
 *
 * No writable state is placed in the executable reserve.  Per-switch state is
 * kept in the factor work words, while Neutralizing Gas derives its state from
 * the live factor list.  That keeps repeated battles and CRO reloads safe.
 */


.equ REM_POKESET_COUNT,                 0x2c
.equ REM_POKESET_COUNT_MAX,             0x2d

.equ REM_FACTOR_ABILITY,                4
.equ REM_FACTOR_ITEM,                   5

@ These event IDs are shared mechanics constants, independent of code placement.
.equ REM_EVENT_ACTPROC_START,           1
.equ REM_EVENT_ACTPROC_END,             2
.equ REM_EVENT_WAZASEQ_START,           3
.equ REM_EVENT_WAZASEQ_END,             4
.equ REM_EVENT_CHECK_SP_PRIORITY,        15
.equ REM_EVENT_GET_WAZA_PRI,            17
.equ REM_EVENT_CHECK_FLYING,            18
.equ REM_EVENT_CALC_AGILITY,            19
.equ REM_EVENT_WAZA_NOEFF_BY_FLYING,    32
.equ REM_EVENT_WAZA_EXECUTE_CHECK_1ST,  35
.equ REM_EVENT_WAZA_EXE_DECIDE,         40
.equ REM_EVENT_WAZA_EXECUTE_EFFECTIVE,  42
.equ REM_EVENT_WAZA_EXECUTE_DONE,       44
.equ REM_EVENT_NOEFFECT_MAMORU,         57
.equ REM_EVENT_NOEFFECT_ABILITY,        58
.equ REM_EVENT_WAZA_HIT_RANK,           64
.equ REM_EVENT_WAZA_POWER,              71
.equ REM_EVENT_ATTACKER_POWER,          74
.equ REM_EVENT_DEFENDER_GUARD,          75
.equ REM_EVENT_CHECK_AFFINITY,          78
.equ REM_EVENT_REWRITE_AFFINITY,        80
.equ REM_EVENT_WAZA_DMG_PROC2,          90
.equ REM_EVENT_WAZA_DMG_PROC3,          91
.equ REM_EVENT_WAZA_DMG_REACTION,       96
.equ REM_EVENT_MEMBER_OUT_FIXED,        106
.equ REM_EVENT_MEMBER_IN,               109
.equ REM_EVENT_MEMBER_IN_COMP,          111
.equ REM_EVENT_RANKEFF_LAST_CHECK,      114
.equ REM_EVENT_RANKEFF_FIXED,           116
.equ REM_EVENT_ADDSICK_CHECKFAIL,       124
.equ REM_EVENT_POKESICK_FIXED,          127
.equ REM_EVENT_USE_ITEM,                138
.equ REM_EVENT_USE_ITEM_TMP,            139
.equ REM_EVENT_WEATHER_CHANGE_AFTER,    150
.equ REM_EVENT_DAMAGEPROC_START,        156
.equ REM_EVENT_DAMAGEPROC_END_HIT_REAL, 158
.equ REM_EVENT_DAMAGE_END_HIT_L1,       159
.equ REM_EVENT_CHANGE_ABILITY_BEFORE,   166
.equ REM_EVENT_CHANGE_ABILITY_AFTER,    167
.equ REM_EVENT_CHECK_PUSHOUT,           168
.equ REM_EVENT_ITEM_CONSUMED,           176
.equ REM_EVENT_CHECK_TAMETURN_SKIP,     178
.equ REM_EVENT_ITEMSET_FIXED,           188
.equ REM_EVENT_FIELD_EFFECT_CALL,       189
.equ REM_EVENT_CHECK_SIDEEFF_PARAM,     190
.equ REM_EVENT_AFTER_MOVE,              195
.equ REM_EVENT_MEMBER_IN_EVO,           203
.equ REM_EVENT_CHANGE_POKE_BEFORE,      204
.equ REM_EVENT_CHANGE_GROUND_AFTER,     206
.equ REM_EVENT_DEAD_AFTER,              208
.equ REM_EVENT_TURN_END,                216

.equ REM_EVAR_POKEID,                   2
.equ REM_EVAR_ATK,                      3
.equ REM_EVAR_DEF,                      4
.equ REM_EVAR_ABILITY_PREV,             15
.equ REM_EVAR_ABILITY_NEXT,             16
.equ REM_EVAR_SP_PRIORITY,               16
.equ REM_EVAR_WAZAID,                   18
.equ REM_EVAR_WAZA_TYPE,                25
.equ REM_EVAR_WAZA_PRI,                 28
.equ REM_EVAR_DAMAGE_TYPE,              30
.equ REM_EVAR_SICKID,                   33
.equ REM_EVAR_STATUS_TYPE,              35
.equ REM_EVAR_VOLUME,                   36
.equ REM_EVAR_FAIL_CAUSE,               38
.equ REM_EVAR_ITEM,                     49
.equ REM_EVAR_DAMAGE,                   54
.equ REM_EVAR_POWER,                    55
.equ REM_EVAR_RATIO,                    57
.equ REM_EVAR_FIX_DAMAGE,               59
.equ REM_EVAR_FIX_DAMAGE_FLAG,          60
.equ REM_EVAR_TYPE_AFFINITY,            61
.equ REM_EVAR_NOEFFECT,                 69
.equ REM_EVAR_FAIL,                     70
.equ REM_EVAR_FLAT,                     81
.equ REM_EVAR_GEN_FLAG,                 87
.equ REM_EVAR_DISABLE_BURN,             88
.equ REM_EVAR_SIDE,                     89
.equ REM_EVAR_SIDE_EFFECT,              90
.equ REM_EVAR_CONTACT,                  97
.equ REM_EVAR_GROUND,                   100
.equ REM_EVAR_RANK_CAUSE,               101
.equ REM_EVAR_SICK_CAUSE,               104

.equ REM_DMG_STATUS,                    0
.equ REM_DMG_PHYSICAL,                  1
.equ REM_DMG_SPECIAL,                   2

.equ REM_TYPE_NORMAL,                   0
.equ REM_TYPE_FIGHTING,                 1
.equ REM_TYPE_GROUND,                   4
.equ REM_TYPE_GHOST,                    7
.equ REM_TYPE_STEEL,                    8
.equ REM_TYPE_FIRE,                     9
.equ REM_TYPE_WATER,                    10
.equ REM_TYPE_GRASS,                    11
.equ REM_TYPE_ELECTRIC,                 12
.equ REM_TYPE_PSYCHIC,                  13
.equ REM_TYPE_ICE,                      14
.equ REM_TYPE_DRAGON,                   15
.equ REM_TYPE_DARK,                     16
.equ REM_TYPE_FAIRY,                    17
.equ REM_TYPE_NULL,                     18

.equ REM_GROUND_NONE,                   0
.equ REM_GROUND_GRASS,                  1
.equ REM_GROUND_MIST,                   2
.equ REM_GROUND_ELECTRIC,               3
.equ REM_GROUND_PSYCHIC,                4

.equ REM_WEATHER_NONE,                  0
.equ REM_WEATHER_SUN,                   1
.equ REM_WEATHER_SNOW,                  3

.equ REM_SICK_PARALYSIS,                1
.equ REM_SICK_SLEEP,                    2
.equ REM_SICK_FREEZE,                   3
.equ REM_SICK_BURN,                     4
.equ REM_SICK_POISON,                   5
.equ REM_SICK_CONFUSION,                6
.equ REM_SICK_YAWN,                     10
.equ REM_SICK_PERISH,                   20
.equ REM_SICK_CHOICE,                   28

.equ REM_HANDEX_SEND_LAST,              53
.equ REM_HANDEX_CHANGE_FORM,            61
.equ REM_HANDEX_ADD_FIELD,              31
.equ REM_HANDEX_REMOVE_FIELD,           32
.equ REM_HANDEX_CHANGE_WEATHER,         33
.equ REM_HANDEX_SET_RANK,               14

.equ REM_WAZAFAIL_ABILITY,               19

.equ REM_BPP_ATK,                       8
.equ REM_BPP_DEF,                       9
.equ REM_BPP_SPATK,                     10
.equ REM_BPP_SPDEF,                     11
.equ REM_BPP_SPEED,                     12
.equ REM_BPP_HP,                        13
.equ REM_BPP_MAX_HP,                    14
.equ REM_BPP_ABILITY,                   16
.equ REM_BPP_ABILITY_EFFECTIVE,         17
.equ REM_BPP_PERM_FLAGS,                0x256

.equ REM_PERM_INTREPID_USED,            0x10
.equ REM_PERM_DAUNTLESS_USED,           0x20
.equ REM_PERM_BALL_FETCH_USED,          0x40
.equ REM_PERM_SUPERSWEET_USED,          0x80

.equ REM_WAZAFLAG_CONTACT,              0
.equ REM_WAZAFLAG_SOUND,                8
.equ REM_WAZAFLAG_WIND,                 26
.equ REM_WAZAPARAM_DAMAGE_TYPE,         2

.equ REM_AFFINITY_IMMUNE,               0
.equ REM_AFFINITY_HALF,                 6
.equ REM_AFFINITY_NEUTRAL,              7

.equ REM_SIDE_TOXIC_SPIKES,             7
.equ REM_SIDE_TAILWIND,                 4
.equ REM_FIELD_GROUND,                  10

.equ REM_DRIVE_SOURCE_NONE,             0
.equ REM_DRIVE_SOURCE_FIELD,            1
.equ REM_DRIVE_SOURCE_BOOSTER,          2
.equ REM_ITEM_BOOSTER_ENERGY,           960

/*
 * Return nonzero when r0 is one of the synthetic Ability IDs.  IDs are
 * represented as a compact 82-bit mask covering 234..315.
 */
.section .text.extended_abilities, "ax", %progbits
.global expanded_ability_is_custom_ability
.type expanded_ability_is_custom_ability, %function
expanded_ability_is_custom_ability:
    sub     r0, r0, #234
    cmp     r0, #81
    movhi   r0, #0
    bxhi    lr
    adr     ip, expanded_ability_ability_masks
    mov     r2, r0, lsr #5
    ldr     r2, [ip, r2, lsl #2]
    and     r0, r0, #31
    mov     r1, #1
    mov     r1, r1, lsl r0
    tst     r2, r1
    movne   r0, #1
    moveq   r0, #0
    bx      lr

.align 2
expanded_ability_ability_masks:
    .word   0x03f964df
    .word   0x3bfffb7f
    .word   0x0003bf87

/*
 * Replacement for the retail Ability-table byte lookup.  A synthetic factor
 * is registered directly; unrelated identities continue through the complete
 * accepted alias chain.
 */
.global register_expansion_ability
.type register_expansion_ability, %function
register_expansion_ability:
    mov     r0, r5
    bl      expanded_ability_is_custom_ability
    cmp     r0, #0
    beq     expanded_ability_registration_parent

    mov     r0, r6
    mov     r1, #REM_BPP_SPEED
    bl      BATTLE_TARGET_081A84
    uxth    r7, r0
    ldrb    r6, [r6, #FINAL_BPP_ID]

    adr     r3, expanded_ability_handler_table
    mov     ip, #216
    str     r6, [sp, #0]
    str     r3, [sp, #4]
    str     ip, [sp, #8]
    str     ip, [sp, #12]
    mov     r3, r7
    mov     r2, #7
    mov     r1, r5
    mov     r0, #REM_FACTOR_ABILITY
    bl      REGISTER_BATTLE_FACTOR
    bl      expanded_ability_registration_post_add
    pop     {r4, r5, r6, r7, r8, pc}

expanded_ability_registration_parent:
    b       effect_ability_dispatch

.align 2
expanded_ability_handler_table:
    .set    expanded_ability_event_index, 1
    .rept   216
    .byte   expanded_ability_event_index
    .space  3
    .word   0
    .set    expanded_ability_event_index, expanded_ability_event_index + 1
    .endr
