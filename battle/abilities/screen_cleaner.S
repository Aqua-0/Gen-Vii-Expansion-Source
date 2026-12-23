/* Process the two sides independently so screens on the holder's side are also
 * removed.
 */
entry_ability_screen_cleaner:
    push    {r4, r5, r6, lr}
    mov     r4, r1
    mov     r5, r2
    mov     r0, #EVAR_POKEID
    bl      READ_EVENT_FIELD
    cmp     r0, r5
    bne     9f

    mov     r0, r4
    mov     r1, #HANDEX_TOKWIN_IN
    mov     r2, r5
    bl      RUN_BATTLE_EFFECT

    mov     r0, r4
    mov     r1, #HANDEX_SIDEEFF_REMOVE
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r6, r0
    mov     r0, #4
    strb    r0, [r6, #4]
    mov     r0, #3
    strb    r0, [r6, #5]
    mov     r0, #0
    strb    r0, [r6, #6]
    mov     r0, #2
    strb    r0, [r6, #7]
    mov     r0, #BTL_MULTI_SIDE_ALL
    strb    r0, [r6, #8]
    mov     r0, r4
    mov     r1, r6
    bl      COMMIT_BATTLE_EFFECT

    mov     r0, r4
    mov     r1, #HANDEX_TOKWIN_OUT
    mov     r2, r5
    bl      RUN_BATTLE_EFFECT
9:
    pop     {r4, r5, r6, pc}
