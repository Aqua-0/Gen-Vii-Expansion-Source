/* Look up the attacker only after confirming the holder took a direct hit.
 * Queue burn against that attacker.
 */
expanded_ability_spicy_spray:
    cmp     r6, #REM_EVENT_WAZA_DMG_REACTION
    bne     finish_ability_event
    bl      expanded_ability_real_hit_on_owner
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #REM_EVAR_ATK
    bl      READ_EVENT_FIELD
    mov     r9, r0
    cmp     r9, r8
    beq     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    mov     r2, r9
    mov     r3, #REM_SICK_BURN
    bl      queue_persistent_status
    b       finish_ability_event
