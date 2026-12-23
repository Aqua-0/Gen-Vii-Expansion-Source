/* After the hit, find the active allied partner and use its form to choose
 * which stat to raise.
 */
effect_order_up:
    cmp     r6, #FINAL_EVENT_DAMAGE_END_HIT_L1
    bne     finish_move_event
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, r5
    mov     r1, r8
    bl      LOOK_UP_BATTLER
    ldrh    r1, [r0, #FINAL_BPP_SPECIES]
    ldr     ip, =977
    cmp     r1, ip
    bne     finish_move_event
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
    mov     r10, r0
    ldrh    r0, [r10, #FINAL_BPP_SPECIES]
    ldr     ip, =978
    cmp     r0, ip
    bne     3f
    mov     r0, r10
    mov     r1, #FINAL_BPP_ABILITY_EFFECTIVE
    bl      READ_BATTLER_FIELD
    ldr     ip, =279
    cmp     r0, ip
    bne     3f
    ldr     r0, [r5, #4]
    mov     r1, r8
    mov     r2, r9
    bl      ARE_ALLIES
    cmp     r0, #0
    beq     3f
    ldrb    r0, [r10, #FINAL_BPP_FORM]
    mov     r3, #1
    cmp     r0, #0
    moveq   r3, #1
    cmp     r0, #1
    moveq   r3, #2
    cmp     r0, #2
    moveq   r3, #5
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    bl      queue_stat_change
    b       finish_move_event
3:
    add     r9, r9, #1
    b       1b
