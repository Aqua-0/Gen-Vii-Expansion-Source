/* Check the defending holder's HP before rewriting the event's type
 * effectiveness.
 */
expanded_ability_tera_shell:
    cmp     r6, #REM_EVENT_REWRITE_AFFINITY
    bne     finish_ability_event
    mov     r0, #REM_EVAR_DEF
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_ability_event
    mov     r0, #REM_EVAR_DAMAGE_TYPE
    bl      READ_EVENT_FIELD
    cmp     r0, #REM_DMG_STATUS
    beq     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    bl      LOOK_UP_BATTLER
    mov     r9, r0
    mov     r1, #REM_BPP_HP
    bl      READ_BATTLER_FIELD
    mov     r10, r0
    mov     r0, r9
    mov     r1, #REM_BPP_MAX_HP
    bl      READ_BATTLER_FIELD
    cmp     r10, r0
    bne     finish_ability_event
    mov     r0, #REM_EVAR_TYPE_AFFINITY
    bl      READ_EVENT_FIELD
    cmp     r0, #REM_AFFINITY_IMMUNE
    beq     finish_ability_event
    mov     r0, #REM_EVAR_TYPE_AFFINITY
    mov     r1, #REM_AFFINITY_HALF
    bl      WRITE_EVENT_FIELD
    mov     r0, r5
    mov     r1, #HANDEX_TOKWIN_IN
    mov     r2, r8
    bl      RUN_BATTLE_EFFECT
    mov     r0, r5
    mov     r1, #HANDEX_TOKWIN_OUT
    mov     r2, r8
    bl      RUN_BATTLE_EFFECT
    b       finish_ability_event
