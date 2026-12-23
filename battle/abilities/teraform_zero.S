/* Entry and ability acquisition share the holder check. Queue weather and
 * terrain removal separately.
 */
expanded_ability_teraform_zero:
    cmp     r6, #REM_EVENT_MEMBER_IN
    beq     1f
    cmp     r6, #REM_EVENT_CHANGE_ABILITY_AFTER
    bne     finish_ability_event
1:
    bl      event_battler_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    mov     r2, #REM_WEATHER_NONE
    bl      queue_weather_change
    mov     r0, r5
    mov     r1, r8
    bl      queue_terrain_removal
    b       finish_ability_event
