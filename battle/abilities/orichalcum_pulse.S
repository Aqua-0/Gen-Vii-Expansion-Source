/* Set weather on entry or ability acquisition. Read current weather again when
 * calculating the holder's attack.
 */
expanded_ability_orichalcum_pulse:
    cmp     r6, #REM_EVENT_MEMBER_IN
    beq     1f
    cmp     r6, #REM_EVENT_CHANGE_ABILITY_AFTER
    beq     1f
    cmp     r6, #REM_EVENT_ATTACKER_POWER
    bne     finish_ability_event
    bl      attacker_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #REM_EVAR_DAMAGE_TYPE
    bl      READ_EVENT_FIELD
    cmp     r0, #REM_DMG_PHYSICAL
    bne     finish_ability_event
    mov     r0, r5
    bl      READ_WEATHER
    cmp     r0, #REM_WEATHER_SUN
    bne     finish_ability_event
    mov     r0, #REM_EVAR_RATIO
    ldr     r1, =0x1555
    bl      SCALE_EVENT_FIELD
    b       finish_ability_event
1:
    bl      event_battler_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    mov     r2, #REM_WEATHER_SUN
    bl      queue_weather_change
    b       finish_ability_event
    .ltorg
