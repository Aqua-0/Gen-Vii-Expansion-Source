/* Entry or ability acquisition sets terrain. The separate attack check reads
 * current terrain so the boost ends when the field changes.
 */
expanded_ability_hadron_engine:
    cmp     r6, #REM_EVENT_MEMBER_IN
    beq     1f
    cmp     r6, #REM_EVENT_CHANGE_ABILITY_AFTER
    beq     1f
    cmp     r6, #REM_EVENT_ATTACKER_POWER
    bne     finish_ability_event
    bl      attacker_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #REM_EVAR_DAMAGE_TYPE
    bl      READ_EVENT_FIELD
    cmp     r0, #REM_DMG_SPECIAL
    bne     finish_ability_event
    mov     r0, r5
    bl      READ_TERRAIN
    cmp     r0, #REM_GROUND_ELECTRIC
    bne     finish_ability_event
    mov     r0, #REM_EVAR_RATIO
    ldr     r1, =0x1555
    bl      SCALE_EVENT_FIELD
    b       finish_ability_event
1:
    bl      event_battler_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    mov     r2, #REM_GROUND_ELECTRIC
    bl      queue_terrain_change
    b       finish_ability_event
    .ltorg
