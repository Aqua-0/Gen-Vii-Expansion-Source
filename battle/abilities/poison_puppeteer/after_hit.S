/*
 * Poison Puppeteer is implemented in the frozen complete-Ability layer, but
 * that handler queued only confusion.  Intercept it here so a successful
 * poison trigger brackets the confusion command with the ordinary Ability
 * window, matching other visible Ability activations.
 */
after_hit_poison_puppeteer:
    cmp     r6, #REM_EVENT_POKESICK_FIXED
    bne     runtime_post_hit_suppress
    mov     r0, #REM_EVAR_SICKID
    bl      READ_EVENT_FIELD
    uxtb    r0, r0
    cmp     r0, #REM_SICK_POISON
    bne     runtime_post_hit_suppress
    mov     r0, #REM_EVAR_ATK
    bl      READ_EVENT_FIELD
    uxtb    r0, r0
    cmp     r0, r8
    bne     runtime_post_hit_suppress
    /*
     * POKESICK_FIXED follows retail Synchronize's event contract:
     * DEF is the newly statused Pokemon and ATK is the status source.
     * POKEID is not published by this event.
     */
    mov     r0, #REM_EVAR_DEF
    bl      READ_EVENT_FIELD
    uxtb    r9, r0
    cmp     r9, r8
    beq     runtime_post_hit_suppress
    mov     r0, r5
    mov     r1, #HANDEX_TOKWIN_IN
    mov     r2, r8
    bl      RUN_BATTLE_EFFECT
    mov     r0, r5
    mov     r1, r8
    mov     r2, r9
    mov     r3, #REM_SICK_CONFUSION
    bl      queue_persistent_status
    mov     r0, r5
    mov     r1, #HANDEX_TOKWIN_OUT
    mov     r2, r8
    bl      RUN_BATTLE_EFFECT
    b       runtime_post_hit_suppress
