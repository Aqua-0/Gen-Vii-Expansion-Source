expanded_ability_mycelium_might:
    cmp     r6, #REM_EVENT_CHECK_SP_PRIORITY
    beq     1f
    cmp     r6, #REM_EVENT_WAZASEQ_START
    beq     2f
    cmp     r6, #REM_EVENT_WAZASEQ_END
    bne     finish_ability_event
    mov     r0, #0
    str     r0, [r4, #0x0c]
    str     r0, [r4, #0x1c]
    b       finish_ability_event
1:
    mov     r0, #REM_EVAR_POKEID
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_ability_event
    mov     r0, #REM_EVAR_DAMAGE_TYPE
    bl      READ_EVENT_FIELD
    cmp     r0, #REM_DMG_STATUS
    bne     finish_ability_event
    mov     r0, #REM_EVAR_SP_PRIORITY
    bl      READ_EVENT_FIELD
    cmp     r0, #1                  /* preserve stronger special ordering */
    bne     finish_ability_event
    mov     r0, #REM_EVAR_SP_PRIORITY
    mov     r1, #0                  /* stock Stall low bracket */
    bl      WRITE_EVENT_FIELD
    b       finish_ability_event
2:
    bl      attacker_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #REM_EVAR_DAMAGE_TYPE
    bl      READ_EVENT_FIELD
    cmp     r0, #REM_DMG_STATUS
    bne     finish_ability_event
    mov     r0, #1
    str     r0, [r4, #0x1c]
expanded_ability_mycelium_callback_anchor:
    adr     r0, expanded_ability_mycelium_callback_anchor
    ldr     r1, expanded_ability_mycelium_callback_delta
    add     r0, r0, r1
    str     r0, [r4, #0x0c]
    b       finish_ability_event
.align 2
expanded_ability_mycelium_callback_delta:
    .word   expanded_ability_mycelium_skip_check - expanded_ability_mycelium_callback_anchor
