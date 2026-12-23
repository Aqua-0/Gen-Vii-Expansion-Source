/* Require a direct contact hit before queuing the countdown on the
 * participants.
 */
expanded_ability_perish_body:
    cmp     r6, #REM_EVENT_WAZA_DMG_REACTION
    bne     finish_ability_event
    bl      expanded_ability_real_contact_hit_on_owner
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #REM_EVAR_ATK
    bl      READ_EVENT_FIELD
    mov     r9, r0
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    mov     r3, #REM_SICK_PERISH
    mov     r10, r8, lsl #3
    orr     r10, r10, #2
    orr     r10, r10, #0x300
    str     r10, [sp]
    bl      queue_status_with_data
    mov     r0, r5
    mov     r1, r8
    mov     r2, r9
    mov     r3, #REM_SICK_PERISH
    str     r10, [sp]
    bl      queue_status_with_data
    b       finish_ability_event
