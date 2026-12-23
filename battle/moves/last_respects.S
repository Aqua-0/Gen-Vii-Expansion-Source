/* ------------------------------------------------------------------------- */
/* Scaling damage and move-linked party/form behavior.                        */

effect_last_respects:
    cmp     r6, #FINAL_EVENT_POWER_BASE
    bne     finish_move_event
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, r8
    bl      effect_party_base
    mov     r9, r0
    add     r10, r9, #6
    mov     r11, #0
1:
    cmp     r9, r10
    bhs     2f
    cmp     r9, r8
    beq     3f
    mov     r0, r5
    mov     r1, r9
    bl      find_battler_including_bench
    cmp     r0, #0
    beq     3f
    bl      IS_FAINTED
    cmp     r0, #0
    addne   r11, r11, #1
3:
    add     r9, r9, #1
    b       1b
2:
    cmp     r11, #5
    movhi   r11, #5
    add     r11, r11, #1
    mov     r0, #50
    mul     r1, r11, r0
    mov     r0, #FINAL_EVAR_BASE_POWER
    bl      WRITE_EVENT_FIELD
    b       finish_move_event
