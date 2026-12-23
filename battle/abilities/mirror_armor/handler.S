/* Cancel the original negative stage change before queuing the reflected
 * change against its source.
 */
expanded_ability_mirror_armor:
    cmp     r6, #REM_EVENT_RANKEFF_LAST_CHECK
    bne     finish_ability_event
    mov     r0, #REM_EVAR_POKEID
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_ability_event
    mov     r0, #REM_EVAR_ATK
    bl      READ_EVENT_FIELD
    mov     r9, r0
    cmp     r9, r8
    beq     finish_ability_event
    cmp     r9, #24
    bhs     finish_ability_event
    mov     r0, #REM_EVAR_VOLUME
    bl      READ_EVENT_FIELD
    cmp     r0, #0
    bge     finish_ability_event
    mov     r10, r0
    mov     r0, #REM_EVAR_STATUS_TYPE
    bl      READ_EVENT_FIELD
    mov     r11, r0
    mov     r0, #REM_EVAR_FAIL
    mov     r1, #1
    bl      WRITE_EVENT_FIELD
    mov     r0, r5
    mov     r1, r8
    mov     r2, r9
    mov     r3, r11
    str     r10, [sp]
    bl      queue_stat_change_with_stack_amount
    b       finish_ability_event
