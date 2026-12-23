/* Event 158 excludes hits absorbed by Substitute. Only the attacker rolls, and
 * values 0 through 29 queue bad poison on the defender.
 */
expanded_ability_toxic_chain:
    cmp     r6, #REM_EVENT_DAMAGEPROC_END_HIT_REAL
    bne     finish_ability_event
    bl      attacker_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #REM_EVAR_DEF
    bl      READ_EVENT_FIELD
    mov     r9, r0
    cmp     r9, r8
    beq     finish_ability_event
    mov     r0, #100
    bl      ROLL_BELOW
    cmp     r0, #30
    bhs     finish_ability_event
    mov     r10, r8, lsl #3
    orr     r10, r10, #1
    orr     r10, r10, #0x0f00
    mov     r0, r5
    mov     r1, r8
    mov     r2, r9
    mov     r3, #REM_SICK_POISON
    str     r10, [sp]
    bl      queue_status_with_data
    b       finish_ability_event
