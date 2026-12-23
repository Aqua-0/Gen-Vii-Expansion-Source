/* Copy positive changes from opponents only. Keep the amount in r10 while
 * reading the stat ID, then pass it on the stack.
 */
expanded_ability_opportunist:
    cmp     r6, #REM_EVENT_RANKEFF_FIXED
    bne     finish_ability_event
    mov     r0, #REM_EVAR_POKEID
    bl      READ_EVENT_FIELD
    mov     r9, r0
    cmp     r9, r8
    beq     finish_ability_event
    ldr     r0, [r5, #4]
    mov     r1, r8
    mov     r2, r9
    bl      ARE_ALLIES
    cmp     r0, #0
    bne     finish_ability_event
    mov     r0, #REM_EVAR_VOLUME
    bl      READ_EVENT_FIELD
    cmp     r0, #0
    ble     finish_ability_event
    mov     r10, r0
    mov     r0, #REM_EVAR_STATUS_TYPE
    bl      READ_EVENT_FIELD
    cmp     r0, #1
    blo     finish_ability_event
    cmp     r0, #7
    bhi     finish_ability_event
    mov     r11, r0
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    mov     r3, r11
    str     r10, [sp]
    bl      queue_stat_change_with_stack_amount
    b       finish_ability_event
