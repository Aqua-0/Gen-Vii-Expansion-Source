/* Recheck the terrain on entry and field changes. The ability-loss path
 * restores the previous type.
 */
expanded_ability_mimicry:
    cmp     r6, #REM_EVENT_MEMBER_IN
    beq     1f
    cmp     r6, #REM_EVENT_CHANGE_GROUND_AFTER
    beq     2f
    cmp     r6, #REM_EVENT_CHANGE_ABILITY_BEFORE
    bne     finish_ability_event
    mov     r0, #REM_EVAR_POKEID
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_ability_event
    ldr     r3, [r4, #0x1c]
    cmp     r3, #0
    beq     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    bl      effect_push_type
    b       finish_ability_event
1:
    bl      event_battler_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
    ldr     r0, [r4, #0x1c]
    cmp     r0, #0
    bne     2f
    mov     r0, r5
    mov     r1, r8
    bl      LOOK_UP_BATTLER
    bl      READ_BATTLER_TYPE
    str     r0, [r4, #0x1c]
2:
    mov     r0, r5
    bl      READ_TERRAIN
    cmp     r0, #REM_GROUND_GRASS
    moveq   r0, #REM_TYPE_GRASS
    beq     3f
    cmp     r0, #REM_GROUND_MIST
    moveq   r0, #REM_TYPE_FAIRY
    beq     3f
    cmp     r0, #REM_GROUND_ELECTRIC
    moveq   r0, #REM_TYPE_ELECTRIC
    beq     3f
    cmp     r0, #REM_GROUND_PSYCHIC
    moveq   r0, #REM_TYPE_PSYCHIC
    beq     3f
    ldr     r0, [r4, #0x1c]
    b       4f
3:
    bl      expanded_ability_make_pure_type
4:
    mov     r3, r0
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    bl      effect_push_type
    b       finish_ability_event
