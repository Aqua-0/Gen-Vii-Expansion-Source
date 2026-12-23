/* Damage start and the hit reaction are separate events. Check the holder
 * before queuing the two defensive drops and three offensive boosts.
 */
expanded_ability_anger_shell:
    cmp     r6, #REM_EVENT_DAMAGEPROC_START
    beq     1f
    cmp     r6, #REM_EVENT_WAZA_DMG_REACTION
    bne     finish_ability_event
    bl      expanded_ability_real_hit_on_owner
    cmp     r0, #0
    beq     finish_ability_event
    ldr     r0, [r4, #0x1c]
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    bl      LOOK_UP_BATTLER
    mov     r9, r0
    mov     r1, #REM_BPP_HP
    bl      READ_BATTLER_FIELD
    mov     r10, r0
    mov     r0, r9
    mov     r1, #2
    bl      DIVIDE_MAX_HP
    cmp     r10, r0
    bhi     finish_ability_event
    mov     r0, #0
    str     r0, [r4, #0x1c]
    mov     r9, #1
2:
    cmp     r9, #6
    bhs     finish_ability_event
    mov     r10, #1
    cmp     r9, #2
    moveq   r10, #-1
    cmp     r9, #4
    moveq   r10, #-1
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    mov     r3, r9
    str     r10, [sp]
    bl      queue_stat_change_with_stack_amount
    add     r9, r9, #1
    b       2b
1:
    mov     r0, #REM_EVAR_DEF
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    mov     r2, #2
    bl      effect_hp_above_fraction
    str     r0, [r4, #0x1c]
    b       finish_ability_event
