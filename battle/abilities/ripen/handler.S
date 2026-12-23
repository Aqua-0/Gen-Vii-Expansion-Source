/* Remember the item at +0x1c before queuing its extra activation. A repeated
 * notification for that berry clears the marker and ends the chain.
 */
expanded_ability_ripen:
    cmp     r6, #REM_EVENT_ITEM_CONSUMED
    bne     finish_ability_event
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
    ldr     r0, [r4, #0x1c]
    cmp     r0, r9
    beq     1f
    str     r9, [r4, #0x1c]
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    mov     r3, r9
    bl      queue_item_activation
    b       finish_ability_event
1:
    mov     r0, #0
    str     r0, [r4, #0x1c]
    b       finish_ability_event
