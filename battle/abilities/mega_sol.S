expanded_ability_mega_sol:
    cmp     r6, #REM_EVENT_WAZA_POWER
    beq     1f
    cmp     r6, #REM_EVENT_CHECK_TAMETURN_SKIP
    bne     finish_ability_event
    bl      attacker_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #REM_EVAR_WAZAID
    bl      READ_EVENT_FIELD
    cmp     r0, #76                 /* Solar Beam */
    ldrne   ip, =669                /* Solar Blade */
    cmpne   r0, ip
    bne     finish_ability_event
    mov     r0, #REM_EVAR_GEN_FLAG
    mov     r1, #1
    bl      WRITE_EVENT_FIELD
    b       finish_ability_event
1:
    bl      attacker_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #REM_EVAR_WAZA_TYPE
    bl      READ_EVENT_FIELD
    cmp     r0, #REM_TYPE_FIRE
    moveq   r1, #0x1800
    beq     2f
    cmp     r0, #REM_TYPE_WATER
    moveq   r1, #0x0800
    bne     finish_ability_event
2:
    mov     r0, #EVAR_WAZA_POWER_RATIO
    bl      SCALE_EVENT_FIELD
    b       finish_ability_event
    .ltorg
