/* Vessel and Tablets check the attacker. Sword and Beads check the defender.
 * Each path keeps the damage category in r11 and excludes its own holder.
 */
expanded_ability_vessel_of_ruin:
    mov     r11, #REM_DMG_SPECIAL
    b       expanded_ability_ruin_attack

expanded_ability_tablets_of_ruin:
    mov     r11, #REM_DMG_PHYSICAL
expanded_ability_ruin_attack:
    cmp     r6, #REM_EVENT_ATTACKER_POWER
    bne     finish_ability_event
    mov     r0, #REM_EVAR_ATK
    bl      READ_EVENT_FIELD
    mov     r10, r0
    cmp     r0, r8
    beq     finish_ability_event
    mov     r0, #REM_EVAR_DAMAGE_TYPE
    bl      READ_EVENT_FIELD
    cmp     r0, r11
    bne     finish_ability_event
    b       expanded_ability_ruin_apply

expanded_ability_sword_of_ruin:
    mov     r11, #REM_DMG_PHYSICAL
    b       expanded_ability_ruin_guard

expanded_ability_beads_of_ruin:
    mov     r11, #REM_DMG_SPECIAL
expanded_ability_ruin_guard:
    cmp     r6, #REM_EVENT_DEFENDER_GUARD
    bne     finish_ability_event
    mov     r0, #REM_EVAR_DEF
    bl      READ_EVENT_FIELD
    mov     r10, r0
    cmp     r0, r8
    beq     finish_ability_event
    mov     r0, #REM_EVAR_DAMAGE_TYPE
    bl      READ_EVENT_FIELD
    cmp     r0, r11
    bne     finish_ability_event
expanded_ability_ruin_apply:
    mov     r0, r4
    mov     r1, r10
    bl      expanded_ability_is_first_applicable_ruin_factor
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #REM_EVAR_RATIO
    mov     r1, #0x0c00
    bl      SCALE_EVENT_FIELD
    b       finish_ability_event
