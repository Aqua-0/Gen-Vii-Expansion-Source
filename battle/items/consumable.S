/* Only the ordinary accuracy miss path reaches this hook. Remember the
 * miss until all targets have been processed. */
record_accuracy_miss:
    push    {r0-r3, ip, lr}
    ldrb    r0, [r6, #FINAL_BPP_ID]
    bl      active_item
    sub     r1, r1, #520
    cmp     r1, #3
    moveq   r1, #1
    streq   r1, [r0, #0x24]
    pop     {r0-r3, ip, pc}

blunder_policy:
    cmp     r6, #REM_EVENT_USE_ITEM
    beq     apply_item
    cmp     r6, #REM_EVENT_WAZA_EXECUTE_DONE
    bne     finish_ability_event
    bl      event_battler_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
    ldr     r0, [r4, #0x24]
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #0
    str     r0, [r4, #0x24]
    mov     r9, #FINAL_BPP_SPEED_RANK
    mov     r10, #2
    b       request_stat_item

throat_spray:
    cmp     r6, #REM_EVENT_USE_ITEM
    beq     apply_item
    cmp     r6, #REM_EVENT_WAZA_EXECUTE_EFFECTIVE
    bne     finish_ability_event
    bl      event_battler_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
    bl      expanded_ability_current_move_is_sound
    cmp     r0, #0
    beq     finish_ability_event
    mov     r9, #FINAL_BPP_SPATK_RANK
    mov     r10, #1
    b       request_stat_item

room_service:
    cmp     r6, #REM_EVENT_USE_ITEM
    beq     apply_item
    cmp     r6, #REM_EVENT_MEMBER_IN_COMP
    cmpne   r6, #REM_EVENT_WAZA_EXECUTE_DONE
    cmpne   r6, #REM_EVENT_ITEMSET_FIXED
    bne     finish_ability_event
    mov     r0, r5
    mov     r1, #1
    bl      FIELD_EFFECT_ACTIVE
    cmp     r0, #0
    beq     finish_ability_event
    mov     r9, #FINAL_BPP_SPEED_RANK
    mov     r10, #-1
    b       request_stat_item

eject_pack:
    cmp     r6, #REM_EVENT_USE_ITEM
    beq     apply_item
    cmp     r6, #REM_EVENT_RANKEFF_FIXED
    bne     finish_ability_event
    bl      event_battler_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #REM_EVAR_VOLUME
    bl      READ_EVENT_FIELD
    cmp     r0, #0
    bge     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    bl      can_eject
    cmp     r0, #0
    beq     finish_ability_event
    mov     r9, #0
    mov     r10, #0
    b       request_stat_item

mirror_herb:
    cmp     r6, #REM_EVENT_USE_ITEM
    beq     apply_item
    cmp     r6, #REM_EVENT_RANKEFF_FIXED
    bne     finish_ability_event
    mov     r0, #REM_EVAR_POKEID
    bl      READ_EVENT_FIELD
    mov     r2, r0
    mov     r1, r8
    ldr     r0, [r5, #4]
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
    sub     r1, r0, #1
    cmp     r1, #6
    bhi     finish_ability_event
    mov     r9, r0

/* Use the normal item activation queue for removal and consumption events.
 * Work words hold the pending stat and signed amount until activation. */
request_stat_item:
    cmp     r9, #0
    beq     1f
    mov     r0, r5
    mov     r1, r8
    bl      LOOK_UP_BATTLER
    mov     r1, r9
    bl      READ_BATTLER_FIELD
    cmp     r10, #0
    moveq   r1, #6
    movgt   r1, #12
    movlt   r1, #0
    cmp     r0, r1
    beq     finish_ability_event
1:
    ldr     r0, [r4, #0x28]
    cmp     r0, #0
    bne     finish_ability_event
    mov     r0, #1
    str     r0, [r4, #0x28]
    str     r9, [r4, #0x1c]
    str     r10, [r4, #0x20]
    mov     r0, r4
    bl      mark_activation
    mov     r0, r5
    mov     r1, #0
    mov     r2, r8
    bl      request_consumption
    b       finish_ability_event

apply_item:
    bl      event_battler_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
    ldr     r0, [r4, #0x28]
    cmp     r0, #1
    bne     finish_ability_event
    mov     r0, #2
    str     r0, [r4, #0x28]
    bl      stat_item_notice
    cmp     r3, #0
    beq     1f
    ldr     r0, [r4, #0x20]
    str     r0, [sp]
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    bl      queue_stat_change_with_stack_amount
    b       finish_ability_event
1:
    /* Eject Button hardcodes its own name. Queue the Pack's message
     * before the standard replacement prompt. */
    mov     r0, r5
    mov     r1, #3
    mov     r2, r8
    bl      BEGIN_BATTLE_EFFECT
    mov     r9, r0
    add     r0, r9, #4
    mov     r1, #2
    ldr     r2, =2131
    bl      SET_EFFECT_MESSAGE
    add     r0, r9, #4
    mov     r1, r8
    bl      APPEND_EFFECT_MESSAGE_ARG
    mov     r0, r5
    mov     r1, r9
    bl      COMMIT_BATTLE_EFFECT
    mov     r0, r5
    mov     r1, #45
    mov     r2, r8
    bl      BEGIN_BATTLE_EFFECT
    mov     r1, r0
    mov     r0, #1
    strb    r8, [r1, #0x4c]
    strb    r0, [r1, #0x4d]
    mov     r0, r5
    bl      COMMIT_BATTLE_EFFECT
    b       finish_ability_event
    .ltorg
