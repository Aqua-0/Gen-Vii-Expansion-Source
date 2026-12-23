/* Move completion loads the form. A later hit checks the loaded form before
 * queuing retaliation and a form change.
 */
expanded_ability_gulp_missile:
    cmp     r6, #REM_EVENT_WAZA_EXECUTE_DONE
    beq     1f
    cmp     r6, #REM_EVENT_WAZA_DMG_REACTION
    bne     finish_ability_event
    bl      expanded_ability_real_hit_on_owner
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    bl      LOOK_UP_BATTLER
    mov     r9, r0
    ldrh    r0, [r9, #FINAL_BPP_SPECIES]
    ldr     ip, =845
    cmp     r0, ip
    bne     finish_ability_event
    ldrb    r10, [r9, #FINAL_BPP_FORM]
    cmp     r10, #1
    blo     finish_ability_event
    cmp     r10, #2
    bhi     finish_ability_event
    mov     r0, #REM_EVAR_ATK
    bl      READ_EVENT_FIELD
    mov     r11, r0
    mov     r0, r5
    mov     r1, r11
    bl      LOOK_UP_BATTLER
    mov     r1, #4
    bl      DIVIDE_MAX_HP
    mov     r3, r0
    mov     r0, r5
    mov     r1, r8
    mov     r2, r11
    bl      queue_damage
    cmp     r10, #1
    bne     3f
    mov     r0, r5
    mov     r1, r8
    mov     r2, r11
    mov     r3, #2
    mvn     r9, #0
    str     r9, [sp]
    bl      queue_stat_change_with_stack_amount
    b       4f
3:
    mov     r0, r5
    mov     r1, r8
    mov     r2, r11
    mov     r3, #REM_SICK_PARALYSIS
    bl      queue_persistent_status
4:
    mov     r0, r5
    mov     r1, r8
    mov     r2, #0
    mov     r3, #0
    bl      queue_form_change
    b       finish_ability_event
1:
    bl      attacker_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #REM_EVAR_WAZAID
    bl      READ_EVENT_FIELD
    cmp     r0, #57
    ldrne   ip, =291
    cmpne   r0, ip
    bne     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    bl      LOOK_UP_BATTLER
    mov     r9, r0
    ldrh    r0, [r9, #FINAL_BPP_SPECIES]
    ldr     ip, =845
    cmp     r0, ip
    bne     finish_ability_event
    ldrb    r0, [r9, #FINAL_BPP_FORM]
    cmp     r0, #0
    bne     finish_ability_event
    mov     r0, r9
    mov     r1, #2
    bl      DIVIDE_MAX_HP
    mov     r10, r0
    mov     r0, r9
    mov     r1, #REM_BPP_HP
    bl      READ_BATTLER_FIELD
    cmp     r0, r10
    movhi   r2, #1
    movls   r2, #2
    mov     r0, r5
    mov     r1, r8
    mov     r3, #0
    bl      queue_form_change
    b       finish_ability_event
    .ltorg
