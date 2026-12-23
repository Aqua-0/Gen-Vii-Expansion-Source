/* Filter for physical hits on the holder before choosing the side that
 * receives the hazard.
 */
expanded_ability_toxic_debris:
    cmp     r6, #REM_EVENT_WAZA_DMG_REACTION
    bne     finish_ability_event
    bl      expanded_ability_real_hit_on_owner
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #REM_EVAR_DAMAGE_TYPE
    bl      READ_EVENT_FIELD
    cmp     r0, #REM_DMG_PHYSICAL
    bne     finish_ability_event
    mov     r0, #REM_EVAR_ATK
    bl      READ_EVENT_FIELD
    bl      FIND_BATTLER_TRAINER
    and     r2, r0, #1
    mov     r0, r8, lsl #3
    orr     r0, r0, #1
    str     r0, [sp]
    mov     r0, #0
    str     r0, [sp, #4]
    mov     r0, r5
    mov     r1, r8
    mov     r3, #REM_SIDE_TOXIC_SPIKES
    bl      effect_push_side_add
    b       finish_ability_event
