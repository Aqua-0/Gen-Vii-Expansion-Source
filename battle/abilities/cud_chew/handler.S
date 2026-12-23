/* Save only berries on the consumption event. Turn-end processing handles the
 * delayed reuse separately.
 */
expanded_ability_cud_chew:
    cmp     r6, #REM_EVENT_ITEM_CONSUMED
    beq     1f
    cmp     r6, #REM_EVENT_TURN_END
    bne     finish_ability_event
    ldr     r0, [r4, #0x20]
    cmp     r0, #0
    beq     finish_ability_event
    subs    r0, r0, #1
    str     r0, [r4, #0x20]
    bne     finish_ability_event
    ldr     r9, [r4, #0x1c]
    cmp     r9, #0
    beq     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    mov     r3, r9
    bl      queue_item_activation
    mov     r0, #0
    str     r0, [r4, #0x1c]
    b       finish_ability_event
1:
    mov     r0, #REM_EVAR_POKEID
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_ability_event
    mov     r0, #REM_EVAR_ITEM
    bl      READ_EVENT_FIELD
    mov     r9, r0
    bl      effect_is_berry
    cmp     r0, #0
    beq     finish_ability_event
    str     r9, [r4, #0x1c]
    mov     r0, #2
    str     r0, [r4, #0x20]
    b       finish_ability_event
