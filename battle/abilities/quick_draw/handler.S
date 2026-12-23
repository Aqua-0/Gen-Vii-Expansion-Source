/* Priority can be queried repeatedly. Mark the roll as spent at +0x1c before
 * drawing, even on failure. The action-end event resets the flag.
 */
expanded_ability_quick_draw:
    cmp     r6, #REM_EVENT_ACTPROC_END
    bne     1f
    mov     r0, #0
    str     r0, [r4, #0x1c]
    b       finish_ability_event
1:
    cmp     r6, #REM_EVENT_GET_WAZA_PRI
    bne     finish_ability_event
    mov     r0, #REM_EVAR_POKEID
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_ability_event
    ldr     r0, [r4, #0x1c]
    cmp     r0, #0
    bne     finish_ability_event
    mov     r0, #1
    str     r0, [r4, #0x1c]
    mov     r0, #100
    bl      ROLL_BELOW
    cmp     r0, #30
    bhs     finish_ability_event
    mov     r0, #REM_EVAR_WAZA_PRI
    bl      READ_EVENT_FIELD
    add     r1, r0, #1
    mov     r0, #REM_EVAR_WAZA_PRI
    bl      WRITE_EVENT_FIELD
    b       finish_ability_event
