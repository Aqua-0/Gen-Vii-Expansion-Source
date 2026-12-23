/* Read the move type at execution time and pack it into both type slots before
 * queuing the change.
 */
expanded_ability_libero:
    cmp     r6, #REM_EVENT_WAZA_EXE_DECIDE
    bne     finish_ability_event
    ldr     r0, [r4, #0x1c]
    cmp     r0, #0
    bne     finish_ability_event
    bl      attacker_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #REM_EVAR_WAZA_TYPE
    bl      READ_EVENT_FIELD
    cmp     r0, #REM_TYPE_NULL
    bhs     finish_ability_event
    mov     r9, r0
    mov     r0, #1
    str     r0, [r4, #0x1c]
    mov     r0, r9
    bl      expanded_ability_make_pure_type
    mov     r3, r0
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    bl      effect_push_type
    b       finish_ability_event
