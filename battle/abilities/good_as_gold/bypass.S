/*
 * Good as Gold needs information which is deliberately absent from the
 * ability immunity check frame.  Keep the frozen cumulative
 * dispatcher addresses intact with the trampoline above and place the full
 * implementation after the Commander reserve.
 *
 * The same section also extends the stock Mold Breaker-family skip callback
 * for canonical Ability ID 283.  The retail callback truncates the candidate
 * sub-ID to one byte before consulting its Gen VII table, so 283 can never
 * match without this precheck.  Every other factor replays the displaced
 * prologue and continues through the complete stock classifier.
 */
.section .text.extended_good_as_gold, "ax", %progbits
.balign 4

.global expanded_ability_mold_breaker_skip_entry
.type expanded_ability_mold_breaker_skip_entry, %function
expanded_ability_mold_breaker_skip_entry:
    cmp     r2, #REM_FACTOR_ABILITY
    bne     1f
    ldr     ip, [sp]               /* candidate Ability sub-ID */
    sub     ip, ip, #256
    cmp     ip, #27                /* 283 - 256 */
    moveq   r0, #1
    bxeq    lr
1:
    push    {r4, lr}               /* displaced stock prologue */
    cmp     r2, #REM_FACTOR_ABILITY
    b       REM_MOLD_BREAKER_SKIP_CONTINUE
.size expanded_ability_mold_breaker_skip_entry, . - expanded_ability_mold_breaker_skip_entry

.global expanded_ability_good_as_gold_full
.type expanded_ability_good_as_gold_full, %function
expanded_ability_good_as_gold_full:
    cmp     r6, #REM_EVENT_NOEFFECT_ABILITY
    bne     finish_ability_event
    mov     r0, #REM_EVAR_DEF
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_ability_event
    mov     r0, #REM_EVAR_ATK
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    beq     finish_ability_event

    /*
     * This event exposes WAZAID but not DAMAGE_TYPE.  Read the move's packed
     * damage-type field directly instead of treating the missing event
     * variable's zero fallback as "status".
     */
    mov     r0, #REM_EVAR_WAZAID
    bl      READ_EVENT_FIELD
    mov     r1, #REM_WAZAPARAM_DAMAGE_TYPE
    bl      READ_MOVE_FIELD
    cmp     r0, #REM_DMG_STATUS
    bne     finish_ability_event

    mov     r0, #REM_EVAR_NOEFFECT
    mov     r1, #1
    bl      WRITE_EVENT_FIELD
    cmp     r0, #0
    beq     finish_ability_event

    mov     r0, r5
    mov     r1, #HANDEX_TOKWIN_IN
    mov     r2, r8
    bl      RUN_BATTLE_EFFECT
    bl      gold_immunity_notice
    mov     r1, #HANDEX_TOKWIN_OUT
    mov     r2, r8
    bl      RUN_BATTLE_EFFECT
    b       finish_ability_event
.size expanded_ability_good_as_gold_full, . - expanded_ability_good_as_gold_full
