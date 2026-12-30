/* Attach custom items to the same event list as expansion abilities. */
.section .item_registration,"ax"
    b       register_held_item
.section .item_weather,"ax"
    bl      defender_weather
.section .item_miss,"ax"
    bl      record_accuracy_miss

.section .item_shield_filter,"ax"
    bl      shield_bypass_check
.section .item_growth,"ax"
    bl      holder_move_weather
.section .item_swift_swim,"ax"
    bl      holder_weather
.section .item_chlorophyll,"ax"
    bl      holder_weather
.section .item_solar_power,"ax"
    bl      holder_weather
.section .item_harvest,"ax"
    bl      holder_weather_r5

.section .item_solar_beam,"ax"
    bl      holder_move_weather
.section .item_weather_ball_type,"ax"
    bl      holder_move_weather
.section .item_weather_ball_power,"ax"
    bl      holder_move_weather
.section .item_weather_ball_check,"ax"
    bl      holder_move_weather
.section .item_rain_dish,"ax"
    bl      holder_weather
.section .item_leaf_guard,"ax"
    bl      holder_weather
.section .item_hydration,"ax"
    bl      holder_weather
.section .item_dry_skin_sun,"ax"
    bl      holder_weather_r5
.section .item_dry_skin_rain,"ax"
    bl      holder_weather_r5
.section .item_skin_sun,"ax"
    bl      holder_weather_r5
.section .item_skin_rain,"ax"
    bl      holder_weather_r5
.section .item_solar_recoil,"ax"
    bl      holder_weather_field
.section .item_solar_chip,"ax"
    bl      holder_weather_field
.section .item_forecast,"ax"
    bl      holder_weather_r5
.section .item_forecast_entry,"ax"
    bl      holder_weather_r6
.section .item_flower_attack,"ax"
    bl      holder_weather_r5
.section .item_flower_defense,"ax"
    bl      holder_weather_r5
.section .item_flower_stat,"ax"
    bl      holder_weather
.section .item_flower_ally,"ax"
    bl      holder_weather_r5
.section .item_flower_friend,"ax"
    bl      holder_weather_r5

.section .text.held_items,"ax"
/* The stock skip callback already saved r4 and lr. Its caller supplied
 * the candidate's battler ID immediately after the ability number. */
shield_bypass_check:
    push    {r4, lr}
    mov     r4, r0
    ldr     r0, [sp, #20]
    bl      active_item
    sub     r1, r1, #884
    cmp     r1, #2
    moveq   r0, #0
    popeq   {r4, pc}
    mov     r0, r4
    pop     {r4, lr}
    b       stock_bypass_table

/* Use the owner saved by each callback. Weather-change events read
 * their new weather directly from the event instead of the field. */
holder_weather_field:
    push    {r4, lr}
    mov     r4, r5
    bl      READ_EVENT_FIELD
    b       filter_holder_weather
holder_weather_r6:
    mov     r1, r6
    b       holder_weather_id
holder_weather_r5:
    mov     r1, r5
    b       holder_weather_id
holder_weather:
    mov     r1, r4
holder_weather_id:
    push    {r4, lr}
    mov     r4, r1
    bl      effective_weather
filter_holder_weather:
    mov     r2, r0
    cmp     r0, #1
    cmpne   r0, #2
    cmpne   r0, #5
    cmpne   r0, #6
    popne   {r4, pc}
    mov     r0, r4
    mov     r4, r2
    bl      active_item
    sub     r1, r1, #520
    cmp     r1, #7
    moveq   r0, #0
    movne   r0, r4
    pop     {r4, pc}


register_held_item:
    mov     r4, #0
    sub     ip, r5, #520
    sub     ip, ip, #2
    cmp     ip, #9
    bls     1f
    sub     ip, r5, #884
    cmp     ip, #1
    cmpne   ip, #2
    bne     stock_item_search
1:
    mov     r0, r6
    mov     r1, #REM_BPP_SPEED
    bl      BATTLE_TARGET_081A84
    uxth    r3, r0
    ldrb    r0, [r6, #FINAL_BPP_ID]
    str     r0, [sp]
    adr     r0, 2f
    ldr     r1, [r0]
    add     r0, r0, r1
    str     r0, [sp, #4]
    mov     r0, #216
    str     r0, [sp, #8]
    mov     r0, #REM_FACTOR_ITEM
    mov     r1, r5
    mov     r2, #8
    bl      REGISTER_BATTLE_FACTOR
    b       stock_item_return
2:
    .word   expanded_ability_handler_table - .

/* Look up the active item factor by battler ID for non-item events. */
active_item:
    push    {r4, lr}
    mov     r4, r0
    bl      expanded_ability_get_factor_head
1:
    cmp     r0, #0
    moveq   r1, #0
    popeq   {r4, pc}
    ldrb    r1, [r0, #0x10]
    cmp     r1, #REM_FACTOR_ITEM
    ldrbeq  r1, [r0, #0x3a]
    cmpeq   r1, r4
    bne     2f
    ldr     r1, [r0, #0x18]
    tst     r1, #0x20000000
    ldrhne  r1, [r0, #0x38]
    popne   {r4, pc}
2:
    ldr     r0, [r0, #4]
    b       1b

check_item_event:
    cmp     r0, #2
    beq     hazard_entry
    cmp     r0, #REM_FACTOR_ITEM
    bne     delegate_to_move_dispatch
    sub     r9, r7, #520
    cmp     r9, #2
    beq     finish_ability_event
    cmp     r9, #3
    beq     blunder_policy
    cmp     r9, #4
    beq     eject_pack
    cmp     r9, #5
    beq     room_service
    cmp     r9, #6
    beq     throat_spray
    cmp     r9, #7
    beq     finish_ability_event
    cmp     r9, #8
    beq     clear_amulet_event
    cmp     r9, #9
    beq     covert_cloak
    cmp     r9, #10
    beq     loaded_dice
    cmp     r9, #11
    beq     mirror_herb
    sub     r9, r7, #884
    cmp     r9, #1
    beq     punching_glove
    cmp     r9, #2
    beq     ability_shield
    b       delegate_to_move_dispatch
