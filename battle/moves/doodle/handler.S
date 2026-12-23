/* Capture the selected target's ability before scanning active allies so all
 * recipients get the same value.
 */
effect_doodle:
    cmp     r6, #FINAL_EVENT_UNCATEGORIZE
    bne     finish_move_event
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, #FINAL_EVAR_TARGET1
    bl      READ_EVENT_FIELD
    mov     r1, r0
    mov     r0, r5
    bl      LOOK_UP_BATTLER
    mov     r1, #FINAL_BPP_ABILITY_EFFECTIVE
    bl      READ_BATTLER_FIELD
    mov     r11, r0
    cmp     r11, #0
    beq     finish_move_event
    mov     r9, #0
1:
    cmp     r9, #24
    bhs     finish_move_event
    mov     r0, r5
    mov     r1, r9
    bl      find_active_battler
    cmp     r0, #0
    beq     2f
    ldr     r0, [r5, #4]
    mov     r1, r8
    mov     r2, r9
    bl      ARE_ALLIES
    cmp     r0, #0
    beq     2f
    mov     r0, r5
    mov     r1, r8
    mov     r2, r9
    mov     r3, r11
    bl      effect_push_ability
2:
    add     r9, r9, #1
    b       1b
