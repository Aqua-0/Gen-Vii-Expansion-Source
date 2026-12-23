/*
 * Quick Draw owns its RNG roll and once-per-action work bit here so adding a
 * presentation probe cannot consume a second random number or suppress the
 * successful priority rewrite.
 */
.global after_hit_quick_draw
.type after_hit_quick_draw, %function
after_hit_quick_draw:
    cmp     r6, #REM_EVENT_ACTPROC_END
    bne     after_hit_quick_draw_priority
    mov     r0, #0
    str     r0, [r4, #0x1c]
    b       runtime_post_hit_suppress
after_hit_quick_draw_priority:
    cmp     r6, #REM_EVENT_GET_WAZA_PRI
    bne     runtime_post_hit_suppress
    mov     r0, #REM_EVAR_POKEID
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     runtime_post_hit_suppress
    ldr     r0, [r4, #0x1c]
    cmp     r0, #0
    bne     runtime_post_hit_suppress
    mov     r0, #1
    str     r0, [r4, #0x1c]
    mov     r0, #100
    bl      ROLL_BELOW
    cmp     r0, #30
    bhs     runtime_post_hit_suppress
    mov     r0, #REM_EVAR_WAZA_PRI
    bl      READ_EVENT_FIELD
    add     r9, r0, #1
    mov     r0, r5
    mov     r1, #HANDEX_TOKWIN_IN
    mov     r2, r8
    bl      RUN_BATTLE_EFFECT
    mov     r0, #REM_EVAR_WAZA_PRI
    mov     r1, r9
    bl      WRITE_EVENT_FIELD
    mov     r0, r5
    mov     r1, #HANDEX_TOKWIN_OUT
    mov     r2, r8
    bl      RUN_BATTLE_EFFECT
    b       runtime_post_hit_suppress

runtime_ability_window_end:
    .ltorg
.size runtime_ability_window_dispatch, .-runtime_ability_window_dispatch
