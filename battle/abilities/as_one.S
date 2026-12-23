/* Both forms share the entry and knockout checks. The entry label selects
 * which stat to raise when the holder scores a knockout.
 */
expanded_ability_as_one_ice:
    mov     r11, #1
    b       expanded_ability_as_one_common
expanded_ability_as_one_shadow:
    mov     r11, #3
expanded_ability_as_one_common:
    cmp     r6, #REM_EVENT_MEMBER_IN
    beq     1f
    cmp     r6, #REM_EVENT_CHANGE_ABILITY_AFTER
    beq     1f
    cmp     r6, #REM_EVENT_DAMAGEPROC_END_HIT_REAL
    bne     finish_ability_event
    bl      expanded_ability_owner_scored_ko
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    mov     r3, r11
    bl      queue_stat_change
    b       finish_ability_event
1:
    bl      event_battler_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
expanded_ability_as_one_callback_anchor:
    adr     r0, expanded_ability_as_one_callback_anchor
    ldr     r1, expanded_ability_as_one_callback_delta
    add     r0, r0, r1
    str     r0, [r4, #0x0c]
    b       finish_ability_event
.align 2
expanded_ability_as_one_callback_delta:
    .word   expanded_ability_as_one_skip_check - expanded_ability_as_one_callback_anchor
