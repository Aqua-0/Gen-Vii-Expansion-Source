/* The local Tera Crystal gates Terapagos's Normal-to-Terastal entry change. */
expanded_ability_tera_shift:
    cmp     r6, #REM_EVENT_MEMBER_IN
    bne     finish_ability_event
    bl      event_battler_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    bl      LOOK_UP_BATTLER
    mov     r9, r0
    ldrh    r0, [r9, #FINAL_BPP_SPECIES]
    ldr     ip, =1024
    cmp     r0, ip
    bne     finish_ability_event
    ldrb    r0, [r9, #FINAL_BPP_FORM]
    cmp     r0, #0
    bne     finish_ability_event
    ldrh    r0, [r9, #FINAL_BPP_ITEM]
    ldr     ip, =962
    cmp     r0, ip
    bne     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    mov     r2, #1
    mov     r3, #1
    bl      queue_form_change
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    ldr     r3, =308
    bl      effect_push_ability
    b       finish_ability_event
    .ltorg
