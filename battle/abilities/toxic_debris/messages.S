/* The hazard and its announcement use the same hit reaction. Resolve the
 * destination side before committing the effect.
 */
unified_toxic_side_add:
    ldr     ip, [sp]
    push    {r4, r5, r6, r7, r8, r9, lr}
    sub     sp, sp, #4
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    mov     r8, ip
    ldr     r9, [sp, #36]
    mov     r0, r4
    mov     r1, #FINAL_HANDEX_SIDE_ADD
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r1, r0
    str     r7, [r1, #4]
    str     r8, [r1, #8]
    str     r9, [r1, #12]
    str     r6, [r1, #16]
    mov r8,r1
    add r0,r8,#20
    ldr r1,=MSG_toxic_spikes
    mov r2,r6
    mov r3,#0
    mov ip,#0
    bl unified_init_message
    mov r1,r8
    mov r0,#1
    strb r0,[r1,#56]
    mov r0,r4
    bl COMMIT_BATTLE_EFFECT
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, r8, r9, pc}



.ltorg

unified_expanded_ability_toxic_debris:
    cmp     r6, #REM_EVENT_WAZA_DMG_REACTION
    bne     finish_ability_event
    bl      expanded_ability_real_hit_on_owner
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #REM_EVAR_DAMAGE_TYPE
    bl      READ_EVENT_FIELD
    cmp     r0, #REM_DMG_PHYSICAL
    bne     finish_ability_event
    mov     r0, #REM_EVAR_ATK
    bl      READ_EVENT_FIELD
    bl      FIND_BATTLER_TRAINER
    and     r2, r0, #1
    mov     r0, r8, lsl #3
    orr     r0, r0, #1
    str     r0, [sp]
    mov     r0, #0
    str     r0, [sp, #4]
    mov     r0, r5
    mov     r1, r8
    mov     r3, #REM_SIDE_TOXIC_SPIKES
    bl      unified_toxic_side_add
    b       finish_ability_event


.ltorg
