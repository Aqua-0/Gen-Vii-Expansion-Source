/* Separate the damage override from the later form change. A weather change
 * can restore the intact form.
 */
expanded_ability_ice_face:
    cmp     r6, #REM_EVENT_WAZA_DMG_PROC2
    beq     1f
    cmp     r6, #REM_EVENT_WAZA_DMG_REACTION
    beq     2f
    cmp     r6, #REM_EVENT_WEATHER_CHANGE_AFTER
    bne     finish_ability_event
    mov     r0, r5
    bl      READ_WEATHER
    cmp     r0, #REM_WEATHER_SNOW
    bne     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    bl      LOOK_UP_BATTLER
    ldrb    r0, [r0, #FINAL_BPP_FORM]
    cmp     r0, #1
    bne     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    mov     r2, #0
    mov     r3, #0
    bl      queue_form_change
    b       finish_ability_event
1:
    mov     r0, #REM_EVAR_DEF
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_ability_event
    mov     r0, #REM_EVAR_ATK
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    beq     finish_ability_event
    mov     r0, #REM_EVAR_DAMAGE_TYPE
    bl      READ_EVENT_FIELD
    cmp     r0, #REM_DMG_PHYSICAL
    bne     finish_ability_event
    mov     r0, #EVAR_MIGAWARI_FLAG
    bl      READ_EVENT_FIELD
    cmp     r0, #0
    bne     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    bl      LOOK_UP_BATTLER
    ldrb    r0, [r0, #FINAL_BPP_FORM]
    cmp     r0, #0
    bne     finish_ability_event
    mov     r0, #REM_EVAR_FIX_DAMAGE
    mov     r1, #0
    bl      WRITE_EVENT_FIELD
    mov     r0, #REM_EVAR_FIX_DAMAGE_FLAG
    mov     r1, #1
    bl      WRITE_EVENT_FIELD
    mov     r0, #1
    str     r0, [r4, #0x1c]
    b       finish_ability_event
2:
    ldr     r0, [r4, #0x1c]
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #0
    str     r0, [r4, #0x1c]
    mov     r0, r5
    mov     r1, r8
    mov     r2, #1
    mov     r3, #1
    bl      queue_form_change
    b       finish_ability_event
