/* ------------------------------------------------------------------------- */
/* Commander: Gen VII adaptation keeps Tatsugiri visible and targetable.      */

effect_commander:
    cmp     r6, #FINAL_EVENT_MEMBER_IN
    bne     finish_move_event
    ldr     r0, [r4, #0x1c]
    cmp     r0, #0
    bne     finish_move_event
    /*
     * The pair can become complete in either order. Requiring the event
     * entrant to be the Commander bearer misses Dondozo switching in second.
     */
    mov     r0, r5
    mov     r1, r8
    bl      find_active_battler
    cmp     r0, #0
    beq     finish_move_event
    mov     r9, #0
1:
    cmp     r9, #24
    bhs     finish_move_event
    cmp     r9, r8
    beq     3f
    mov     r0, r5
    mov     r1, r9
    bl      find_active_battler
    cmp     r0, #0
    beq     3f
    ldrh    r0, [r0, #FINAL_BPP_SPECIES]
    ldr     ip, =977
    cmp     r0, ip
    bne     3f
    ldr     r0, [r5, #4]
    mov     r1, r8
    mov     r2, r9
    bl      ARE_ALLIES
    cmp     r0, #0
    beq     3f
    mov     r10, #1
2:
    mov     r0, r5
    mov     r1, r8
    mov     r2, r9
    mov     r3, r10
    mov     r11, #2
    str     r11, [sp]
    bl      queue_stat_change_with_stack_amount
    add     r10, r10, #1
    cmp     r10, #6
    blo     2b
    mov     r0, #1
    str     r0, [r4, #0x1c]
    b       finish_move_event
3:
    add     r9, r9, #1
    b       1b
