/* Handle move selection separately from the physical power modifier. Both
 * checks run against the attacking holder.
 */
expanded_ability_gorilla_tactics:
    cmp     r6, #REM_EVENT_ATTACKER_POWER
    beq     1f
    cmp     r6, #REM_EVENT_WAZA_EXE_DECIDE
    bne     finish_ability_event
    bl      attacker_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #REM_EVAR_WAZAID
    bl      READ_EVENT_FIELD
    ldr     r1, [r4, #0x1c]
    cmp     r1, #0
    streq   r0, [r4, #0x1c]
    beq     finish_ability_event
    cmp     r0, r1
    beq     finish_ability_event
    mov     r0, #REM_EVAR_WAZAID
    bl      WRITE_EVENT_FIELD
    b       finish_ability_event
1:
    bl      attacker_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #REM_EVAR_DAMAGE_TYPE
    bl      READ_EVENT_FIELD
    cmp     r0, #REM_DMG_PHYSICAL
    bne     finish_ability_event
    mov     r0, #REM_EVAR_RATIO
    mov     r1, #0x1800
    bl      SCALE_EVENT_FIELD
    b       finish_ability_event
