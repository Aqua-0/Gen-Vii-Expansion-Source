/* On entry, scan active allies and use the recipient's maximum HP to calculate
 * healing.
 */
expanded_ability_hospitality:
    cmp     r6, #REM_EVENT_MEMBER_IN
    bne     finish_ability_event
    bl      event_battler_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
    mov     r9, #0
1:
    cmp     r9, #24
    bhs     finish_ability_event
    cmp     r9, r8
    beq     2f
    mov     r0, r5
    mov     r1, r9
    bl      find_active_battler
    cmp     r0, #0
    beq     2f
    mov     r10, r0
    ldr     r0, [r5, #4]
    mov     r1, r8
    mov     r2, r9
    bl      ARE_ALLIES
    cmp     r0, #0
    beq     2f
    mov     r0, r10
    mov     r1, #REM_BPP_HP
    bl      READ_BATTLER_FIELD
    mov     r11, r0
    mov     r0, r10
    mov     r1, #REM_BPP_MAX_HP
    bl      READ_BATTLER_FIELD
    cmp     r11, r0
    bhs     2f
    mov     r0, r10
    mov     r1, #4
    bl      DIVIDE_MAX_HP
    mov     r3, r0
    mov     r0, r5
    mov     r1, r8
    mov     r2, r9
    bl      queue_hp_change
    b       finish_ability_event
2:
    add     r9, r9, #1
    b       1b
