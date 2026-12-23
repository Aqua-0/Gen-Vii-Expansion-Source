/* The turn-end event chooses the other form and queues the change for the
 * holder.
 */
expanded_ability_hunger_switch:
    cmp     r6, #REM_EVENT_TURN_END
    bne     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    bl      LOOK_UP_BATTLER
    mov     r9, r0
    ldrh    r0, [r9, #FINAL_BPP_SPECIES]
    ldr     ip, =877
    cmp     r0, ip
    bne     finish_ability_event
    ldrb    r2, [r9, #FINAL_BPP_FORM]
    eor     r2, r2, #1
    and     r2, r2, #1
    mov     r0, r5
    mov     r1, r8
    mov     r3, #0
    bl      queue_form_change
    b       finish_ability_event
    .ltorg
