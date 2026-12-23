/* r0=flow, r1=user, r2=target, r3=item. */
expanded_ability_push_set_item:
    push    {r4, r5, r6, r7, lr}
    sub     sp, sp, #4
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    mov     r0, r4
    mov     r1, #FINAL_HANDEX_SET_ITEM
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r1, r0
    strh    r7, [r1, #4]
    mov     r0, #0
    strb    r6, [r1, #6]
    strb    r0, [r1, #7]
    strb    r0, [r1, #8]
    strb    r0, [r1, #9]
    strb    r0, [r1, #10]
    mov     r0, r4
    bl      COMMIT_BATTLE_EFFECT
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, pc}

/* r0=flow, r1=user, r2=target, r3=item. */
queue_item_activation:
    push    {r4, r5, r6, r7, lr}
    sub     sp, sp, #4
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    mov     r0, r4
    mov     r1, #FINAL_HANDEX_ITEM_SP
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r1, r0
    ldr     r0, [r1]
    orr     r0, r0, #0x800000
    str     r0, [r1]
    strb    r6, [r1, #4]
    mov     r0, #1
    strb    r0, [r1, #5]
    strh    r7, [r1, #6]
    mov     r0, r4
    bl      COMMIT_BATTLE_EFFECT
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, pc}

/*
 * r0=flow, r1=user, r2=target, r3=sick, entry [sp]=raw SICKCONT low word.
 */
queue_status_with_data:
    ldr     ip, [sp]
    push    {r4, r5, r6, r7, r8, lr}
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    mov     r8, ip
    mov     r0, r4
    mov     r1, #FINAL_HANDEX_ADD_SICK
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r1, r0
    strh    r7, [r1, #4]
    str     r8, [r1, #8]
    mov     r0, #0
    str     r0, [r1, #12]
    strb    r0, [r1, #16]
    mov     r0, #1
    strb    r0, [r1, #17]
    mov     r0, #0
    strb    r0, [r1, #18]
    strb    r0, [r1, #19]
    strb    r6, [r1, #20]
    strb    r0, [r1, #21]
    mov     r0, r4
    bl      COMMIT_BATTLE_EFFECT
    pop     {r4, r5, r6, r7, r8, pc}

/*
 * r0=flow, r1=user, r2=form.
 * r3 bit 0 retains the form through switching; bit 8 suppresses the
 * on-field Ability window for an intentionally off-field form change.
 */
queue_form_change:
    push    {r4, r5, r6, r7, lr}
    sub     sp, sp, #4
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    mov     r0, r4
    mov     r1, #REM_HANDEX_CHANGE_FORM
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r1, r0
    tst     r7, #0x100
    bne     1f
    ldr     r0, [r1]
    orr     r0, r0, #0x800000
    str     r0, [r1]
1:
    strb    r5, [r1, #4]
    strb    r6, [r1, #5]
    strb    r7, [r1, #6]
    mov     r0, r4
    bl      COMMIT_BATTLE_EFFECT
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, pc}

/* r0=flow, r1=user, r2=ground; install a five-turn terrain. */
queue_terrain_change:
    push    {r4, r5, r6, r7, lr}
    sub     sp, sp, #12
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r0, r4
    mov     r1, #REM_HANDEX_ADD_FIELD
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r7, r0
    ldr     r0, [r7]
    orr     r0, r0, #0x800000
    str     r0, [r7]
    mov     r0, #REM_FIELD_GROUND
    strb    r0, [r7, #4]
    strb    r6, [r7, #5]
    mov     r0, sp
    mov     r1, r5
    mov     r2, #5
    bl      BUILD_TIMED_STATUS
    ldrd    r0, r1, [sp]
    strd    r0, r1, [r7, #8]
    mov     r0, r4
    mov     r1, r7
    bl      COMMIT_BATTLE_EFFECT
    add     sp, sp, #12
    pop     {r4, r5, r6, r7, pc}

/* r0=flow, r1=user; remove the active terrain effect. */
queue_terrain_removal:
    push    {r4, r5, lr}
    sub     sp, sp, #4
    mov     r4, r0
    mov     r5, r1
    mov     r0, r4
    mov     r1, #REM_HANDEX_REMOVE_FIELD
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r1, r0
    mov     r0, #REM_FIELD_GROUND
    str     r0, [r1, #4]
    mov     r0, r4
    bl      COMMIT_BATTLE_EFFECT
    add     sp, sp, #4
    pop     {r4, r5, pc}

/* r0=flow, r1=user, r2=weather; five turns, or zero when clearing. */
queue_weather_change:
    push    {r4, r5, r6, lr}
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r0, r4
    mov     r1, #REM_HANDEX_CHANGE_WEATHER
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r1, r0
    ldr     r0, [r1]
    orr     r0, r0, #0x800000
    str     r0, [r1]
    strb    r6, [r1, #4]
    cmp     r6, #REM_WEATHER_NONE
    moveq   r0, #0
    movne   r0, #5
    strb    r0, [r1, #5]
    mov     r0, #0
    strb    r0, [r1, #6]
    strb    r0, [r1, #7]
    mov     r0, r4
    bl      COMMIT_BATTLE_EFFECT
    pop     {r4, r5, r6, pc}

/*
 * r0=flow, r1=user, r2=target, r3=source BPP.
 * Costar copies all seven ordinary rank stages, but not critical-hit rank.
 */
expanded_ability_push_copy_ranks:
    push    {r4, r5, r6, r7, r8, r9, r10, lr}
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    mov     r0, r4
    mov     r1, #REM_HANDEX_SET_RANK
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r8, r0
    strb    r6, [r8, #4]
    mov     r9, #1
1:
    mov     r0, r7
    mov     r1, r9
    bl      READ_BATTLER_FIELD
    add     r1, r8, r9
    add     r1, r1, #4
    strb    r0, [r1]
    add     r9, r9, #1
    cmp     r9, #8
    blo     1b
    mov     r0, r4
    mov     r1, r6
    bl      LOOK_UP_BATTLER
    ldrb    r0, [r0, #FINAL_BPP_CRIT_RANK]
    strb    r0, [r8, #12]
    mov     r0, r4
    mov     r1, r8
    bl      COMMIT_BATTLE_EFFECT
    pop     {r4, r5, r6, r7, r8, r9, r10, pc}
