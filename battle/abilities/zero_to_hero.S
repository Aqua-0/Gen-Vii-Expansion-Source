/* Wait for the switch-out event before checking the departing battler and
 * scheduling its form change.
 */
expanded_ability_zero_to_hero:
    cmp     r6, #REM_EVENT_MEMBER_OUT_FIXED
    bne     finish_ability_event
    mov     r0, #REM_EVAR_POKEID
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    bl      LOOK_UP_BATTLER
    mov     r9, r0
    ldrh    r0, [r9, #FINAL_BPP_SPECIES]
    ldr     ip, =964
    cmp     r0, ip
    bne     finish_ability_event
    ldrb    r0, [r9, #FINAL_BPP_FORM]
    cmp     r0, #0
    bne     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    mov     r2, #1
    mov     r3, #1
    orr     r3, r3, #0x100
    bl      queue_form_change
    b       finish_ability_event
    .ltorg
