/* Wait until the poison status is confirmed before queuing confusion.
 */
expanded_ability_poison_puppeteer:
    cmp     r6, #REM_EVENT_POKESICK_FIXED
    bne     finish_ability_event
    mov     r0, #REM_EVAR_SICKID
    bl      READ_EVENT_FIELD
    cmp     r0, #REM_SICK_POISON
    bne     finish_ability_event
    mov     r0, #REM_EVAR_ATK
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_ability_event
    mov     r0, #REM_EVAR_POKEID
    bl      READ_EVENT_FIELD
    mov     r9, r0
    cmp     r9, r8
    beq     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    mov     r2, r9
    mov     r3, #REM_SICK_CONFUSION
    bl      queue_persistent_status
    b       finish_ability_event
