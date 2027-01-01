/* Keep Clangorous Soul sound-based for Throat Spray. Only skip Soundproof
 * when the holder is both the user and the target. */
soundproof_check_user:
    cmp     r7, #43                /* Soundproof */
    bne     runtime_ability_window_dispatch
    cmp     r6, #REM_EVENT_NOEFFECT_ABILITY
    bne     runtime_post_hit_parent
    mov     r0, #REM_EVAR_ATK
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     runtime_post_hit_parent
    mov     r0, #REM_EVAR_DEF
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    beq     runtime_post_hit_suppress
    b       runtime_post_hit_parent
