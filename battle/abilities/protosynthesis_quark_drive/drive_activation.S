/*
 * Protosynthesis and Quark Drive lifecycle.
 *
 * Factor work:
 *   +0x1c = selected rank ID (Attack..Speed = 1..5, zero while inactive)
 *   +0x20 = activation source (none, field, or consumed Booster Energy)
 *   +0x24 = field activation dirtied while Neutralizing Gas blocked events
 *
 * The selected stat is captured when the effect activates, not lazily on its
 * first damage/speed query.  A field-backed activation ends only with that
 * Ability's own field condition and can immediately fall back to a held
 * Booster Energy.  A Booster-backed activation survives later field changes.
 */
.section .text.extended_drive, "ax", %progbits
.balign 4

/*
 * Tail target from expanded_ability_event_factor_entry while Gas is active.  Record
 * only lifecycle events which can change the eventual Drive state, then use
 * the original common exit to restore the dispatcher's saved registers.
 */
.global expanded_ability_drive_gas_skip_entry
.type expanded_ability_drive_gas_skip_entry, %function
expanded_ability_drive_gas_skip_entry:
    ldrh    r0, [r7, #0x38]
    sub     r0, r0, #256
    cmp     r0, #25                 /* Protosynthesis */
    beq     0f
    cmp     r0, #26                 /* Quark Drive */
    bne     expanded_ability_event_entry_exit
0:
    mov     r1, r0

    ldr     r0, [sp, #8]            /* saved event ID */
    cmp     r0, #REM_EVENT_MEMBER_IN_COMP
    beq     1f
    cmp     r0, #REM_EVENT_CHANGE_ABILITY_AFTER
    beq     1f
    cmp     r0, #REM_EVENT_ITEMSET_FIXED
    beq     1f
    cmp     r1, #25
    cmpeq   r0, #REM_EVENT_WEATHER_CHANGE_AFTER
    beq     1f
    cmp     r1, #26
    cmpeq   r0, #REM_EVENT_CHANGE_GROUND_AFTER
    bne     expanded_ability_event_entry_exit
1:
    ldr     r0, [r7, #0x20]
    cmp     r0, #REM_DRIVE_SOURCE_BOOSTER
    movne   r0, #1
    strne   r0, [r7, #0x24]
    b       expanded_ability_event_entry_exit
.size expanded_ability_drive_gas_skip_entry, . - expanded_ability_drive_gas_skip_entry

.global expanded_ability_drive_full
.type expanded_ability_drive_full, %function
expanded_ability_drive_full:
    cmp     r6, #REM_EVENT_ATTACKER_POWER
    beq     expanded_ability_drive_power
    cmp     r6, #REM_EVENT_DEFENDER_GUARD
    beq     expanded_ability_drive_guard
    cmp     r6, #REM_EVENT_CALC_AGILITY
    beq     expanded_ability_drive_speed

    cmp     r6, #REM_EVENT_MEMBER_IN_COMP
    beq     expanded_ability_drive_sync
    cmp     r6, #REM_EVENT_CHANGE_ABILITY_AFTER
    beq     expanded_ability_drive_sync
    cmp     r6, #REM_EVENT_ITEMSET_FIXED
    beq     expanded_ability_drive_item_set

    cmp     r6, #REM_EVENT_WEATHER_CHANGE_AFTER
    bne     1f
    sub     ip, r7, #256
    cmp     ip, #25
    beq     expanded_ability_drive_sync
    b       finish_ability_event
1:
    cmp     r6, #REM_EVENT_CHANGE_GROUND_AFTER
    bne     finish_ability_event
    sub     ip, r7, #256
    cmp     ip, #26
    beq     expanded_ability_drive_sync
    b       finish_ability_event

expanded_ability_drive_item_set:
    mov     r0, #REM_EVAR_POKEID
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_ability_event

expanded_ability_drive_sync:
    mov     r0, r5
    mov     r1, r7
    mov     r2, r8
    mov     r3, r4
    bl      expanded_ability_drive_reconcile
    b       finish_ability_event

expanded_ability_drive_speed:
    mov     r0, #REM_EVAR_POKEID
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_ability_event
    mov     r10, #5
    bl      expanded_ability_drive_get_selected
    cmp     r0, r10
    bne     finish_ability_event
    mov     r0, #REM_EVAR_RATIO
    mov     r1, #0x1800
    bl      SCALE_EVENT_FIELD
    b       finish_ability_event

expanded_ability_drive_power:
    bl      attacker_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #REM_EVAR_DAMAGE_TYPE
    bl      READ_EVENT_FIELD
    cmp     r0, #REM_DMG_PHYSICAL
    moveq   r10, #1
    cmpne   r0, #REM_DMG_SPECIAL
    moveq   r10, #3
    bne     finish_ability_event
    b       expanded_ability_drive_apply

expanded_ability_drive_guard:
    mov     r0, #REM_EVAR_DEF
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_ability_event
    mov     r0, #REM_EVAR_DAMAGE_TYPE
    bl      READ_EVENT_FIELD
    cmp     r0, #REM_DMG_PHYSICAL
    moveq   r10, #2
    cmpne   r0, #REM_DMG_SPECIAL
    moveq   r10, #4
    bne     finish_ability_event

expanded_ability_drive_apply:
    bl      expanded_ability_drive_get_selected
    cmp     r0, r10
    bne     finish_ability_event
    mov     r0, #REM_EVAR_RATIO
    ldr     r1, =0x14cd
    bl      SCALE_EVENT_FIELD
    b       finish_ability_event
.size expanded_ability_drive_full, . - expanded_ability_drive_full

/* Reconcile missed Gas transitions before every stat query. */
.type expanded_ability_drive_get_selected, %function
expanded_ability_drive_get_selected:
    mov     r0, r5
    mov     r1, r7
    mov     r2, r8
    mov     r3, r4
    b       expanded_ability_drive_reconcile
.size expanded_ability_drive_get_selected, . - expanded_ability_drive_get_selected

/*
 * r0=flow, r1=Ability ID, r2=owner, r3=factor.
 * Return the active selected rank ID, or zero.
 */
.global expanded_ability_drive_reconcile
.type expanded_ability_drive_reconcile, %function
expanded_ability_drive_reconcile:
    push    {r4, r5, r6, r7, r8, r9, r10, lr}
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    ldr     r8, [r7, #0x20]
    cmp     r8, #REM_DRIVE_SOURCE_BOOSTER
    beq     8f

    ldr     r9, [r7, #0x24]
    mov     r0, #0
    str     r0, [r7, #0x24]
    cmp     r9, #0
    beq     1f
    cmp     r8, #REM_DRIVE_SOURCE_FIELD
    moveq   r8, #REM_DRIVE_SOURCE_NONE
1:

    mov     r0, r4
    mov     r1, r5
    bl      expanded_ability_drive_field_active
    cmp     r0, #0
    beq     2f
    cmp     r8, #REM_DRIVE_SOURCE_FIELD
    beq     8f
    mov     r0, r4
    mov     r1, r6
    mov     r2, r7
    mov     r3, #REM_DRIVE_SOURCE_FIELD
    bl      expanded_ability_drive_activate
    pop     {r4, r5, r6, r7, r8, r9, r10, pc}

2:
    mov     r0, #REM_DRIVE_SOURCE_NONE
    str     r0, [r7, #0x1c]
    str     r0, [r7, #0x20]
    mov     r8, r0
    mov     r0, r4
    mov     r1, r6
    bl      LOOK_UP_BATTLER
    ldrh    r0, [r0, #FINAL_BPP_ITEM]
    ldr     ip, =REM_ITEM_BOOSTER_ENERGY
    cmp     r0, ip
    bne     8f
    mov     r0, r4
    mov     r1, r6
    mov     r2, r7
    mov     r3, #REM_DRIVE_SOURCE_BOOSTER
    bl      expanded_ability_drive_activate
    pop     {r4, r5, r6, r7, r8, r9, r10, pc}

8:
    mov     r0, #0
    str     r0, [r7, #0x24]
    ldr     r0, [r7, #0x1c]
    pop     {r4, r5, r6, r7, r8, r9, r10, pc}
.size expanded_ability_drive_reconcile, . - expanded_ability_drive_reconcile

/*
 * r0=flow, r1=owner, r2=factor, r3=source.
 * Snapshot the highest rank-adjusted stat and announce the activation.
 */
.global expanded_ability_drive_activate
.type expanded_ability_drive_activate, %function
expanded_ability_drive_activate:
    push    {r4, r5, r6, r7, r8, r9, r10, lr}
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    bl      expanded_ability_highest_stat
    mov     r8, r0
    str     r8, [r6, #0x1c]
    str     r7, [r6, #0x20]
    mov     r0, #0
    str     r0, [r6, #0x24]

    mov     r0, r4
    mov     r1, #HANDEX_TOKWIN_IN
    mov     r2, r5
    bl      RUN_BATTLE_EFFECT
    mov     r0, r4
    mov     r1, #HANDEX_TOKWIN_OUT
    mov     r2, r5
    bl      RUN_BATTLE_EFFECT

    cmp     r7, #REM_DRIVE_SOURCE_BOOSTER
    bne     1f
    mov     r0, r4
    mov     r1, r5
    mov     r2, r5
    mov     r3, #0
    bl      expanded_ability_push_set_item
1:
    mov     r0, r8
    pop     {r4, r5, r6, r7, r8, r9, r10, pc}
.size expanded_ability_drive_activate, . - expanded_ability_drive_activate

.ltorg
