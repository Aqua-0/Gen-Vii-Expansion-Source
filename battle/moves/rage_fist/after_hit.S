/* Rage Fist counts the factor owner only when it is the struck target. */
after_hit_rage_fist:
    cmp     r6, #FINAL_EVENT_DAMAGE_END_HIT
    bne     runtime_post_hit_parent
    mov     r0, #FINAL_EVAR_TARGET1
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     runtime_post_hit_suppress
    ldr     r0, [r4, #0x1c]
    cmp     r0, #6
    addlo   r0, r0, #1
    strlo   r0, [r4, #0x1c]
    b       runtime_post_hit_suppress
