/*
 * Replicate Tri Attack's native selector at WAZA_SICK, but retain the 50
 * percent chance supplied by Dire Claw's move record.  The status builder gives
 * sleep its engine-random duration and creates the exact container consumed
 * by the common add-sickness path.
 */
after_hit_dire_claw:
    cmp     r6, #RUNTIME_EVENT_WAZA_SICK
    bne     runtime_post_hit_suppress
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     runtime_post_hit_suppress
    mov     r0, #3
    bl      ROLL_BELOW
    cmp     r0, #0
    moveq   r11, #FINAL_SICK_PARALYSIS
    cmp     r0, #1
    moveq   r11, #FINAL_SICK_SLEEP
    cmp     r0, #2
    moveq   r11, #FINAL_SICK_POISON
    sub     sp, sp, #8
    mov     r0, sp
    mov     r1, r11
    mov     r2, r8
    bl      BUILD_STATUS_DATA
    mov     r0, #RUNTIME_EVAR_SICKID
    mov     r1, r11
    bl      WRITE_EVENT_FIELD
    mov     r0, #RUNTIME_EVAR_SICKCONT
    bl      READ_EVENT_FIELD
    mov     r10, r0
    ldrd    r0, r1, [sp]
    strd    r0, r1, [r10]
    add     sp, sp, #8
    b       runtime_post_hit_suppress
