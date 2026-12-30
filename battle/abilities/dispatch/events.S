/* r4 holds the factor, r5 the battle state, r6 the event ID, r7 the move or
 * ability ID and r8 the holder. Handlers branch back to
 * finish_ability_event to release this shared stack frame.
 */
/*
 * Identity dispatcher.  All synthetic-factor paths return zero so the retail
 * table walker never touches the null callbacks.  Unrelated factors restore the caller
 * registers and branch directly to the move dispatcher.
 */
.global expanded_ability_event_dispatch
.type expanded_ability_event_dispatch, %function
expanded_ability_event_dispatch:
    push    {r4, r5, r6, r7, r8, r9, r10, r11, lr}
    sub     sp, sp, #12
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    ldrb    r0, [r4, #0x10]
    ldrh    r7, [r4, #0x38]
    ldrb    r8, [r4, #0x3a]
    cmp     r0, #FINAL_FACTOR_MOVE
    bne     1f
    ldr     ip, =856
    cmp     r7, ip
    beq     expanded_ability_order_up
    b       delegate_to_move_dispatch
1:
    cmp     r0, #REM_FACTOR_ABILITY
    bne     check_item_event
    mov     r0, r7
    bl      expanded_ability_is_custom_ability
    cmp     r0, #0
    beq     delegate_to_move_dispatch

    cmp     r7, #234
    beq     expanded_ability_intrepid_sword
    cmp     r7, #235
    beq     expanded_ability_dauntless_shield
    cmp     r7, #236
    beq     expanded_ability_libero
    cmp     r7, #237
    beq     expanded_ability_ball_fetch
    cmp     r7, #238
    beq     expanded_ability_cotton_down
    cmp     r7, #240
    beq     expanded_ability_mirror_armor
    cmp     r7, #241
    beq     expanded_ability_gulp_missile
    cmp     r7, #244
    beq     expanded_ability_punk_rock
    cmp     r7, #247
    beq     expanded_ability_ripen
    cmp     r7, #248
    beq     expanded_ability_ice_face
    cmp     r7, #250
    beq     expanded_ability_mimicry
    cmp     r7, #253
    beq     expanded_ability_perish_body
    cmp     r7, #254
    beq     expanded_ability_wandering_spirit
    cmp     r7, #255
    beq     expanded_ability_gorilla_tactics
    cmp     r7, #256
    beq     finish_ability_event
    ldr     ip, =257
    cmp     r7, ip
    beq     expanded_ability_pastel_veil
    ldr     ip, =258
    cmp     r7, ip
    beq     expanded_ability_hunger_switch
    ldr     ip, =259
    cmp     r7, ip
    beq     expanded_ability_quick_draw
    ldr     ip, =266
    cmp     r7, ip
    beq     expanded_ability_as_one_ice
    ldr     ip, =267
    cmp     r7, ip
    beq     expanded_ability_as_one_shadow
    ldr     ip, =268
    cmp     r7, ip
    beq     expanded_ability_lingering_aroma
    ldr     ip, =269
    cmp     r7, ip
    beq     expanded_ability_seed_sower
    ldr     ip, =270
    cmp     r7, ip
    beq     expanded_ability_thermal_exchange
    ldr     ip, =271
    cmp     r7, ip
    beq     expanded_ability_anger_shell
    ldr     ip, =272
    cmp     r7, ip
    beq     expanded_ability_purifying_salt
    ldr     ip, =274
    cmp     r7, ip
    beq     expanded_ability_wind_rider
    ldr     ip, =275
    cmp     r7, ip
    beq     expanded_ability_guard_dog
    ldr     ip, =277
    cmp     r7, ip
    beq     expanded_ability_wind_power
    ldr     ip, =278
    cmp     r7, ip
    beq     expanded_ability_zero_to_hero
    ldr     ip, =279
    cmp     r7, ip
    beq     expanded_ability_commander
    ldr     ip, =280
    cmp     r7, ip
    beq     expanded_ability_electromorphosis
    ldr     ip, =281
    cmp     r7, ip
    beq     expanded_ability_protosynthesis
    ldr     ip, =282
    cmp     r7, ip
    beq     expanded_ability_quark_drive
    ldr     ip, =283
    cmp     r7, ip
    beq     expanded_ability_good_as_gold
    ldr     ip, =284
    cmp     r7, ip
    beq     expanded_ability_vessel_of_ruin
    ldr     ip, =285
    cmp     r7, ip
    beq     expanded_ability_sword_of_ruin
    ldr     ip, =286
    cmp     r7, ip
    beq     expanded_ability_tablets_of_ruin
    ldr     ip, =287
    cmp     r7, ip
    beq     expanded_ability_beads_of_ruin
    ldr     ip, =288
    cmp     r7, ip
    beq     expanded_ability_orichalcum_pulse
    ldr     ip, =289
    cmp     r7, ip
    beq     expanded_ability_hadron_engine
    ldr     ip, =290
    cmp     r7, ip
    beq     expanded_ability_opportunist
    ldr     ip, =291
    cmp     r7, ip
    beq     expanded_ability_cud_chew
    ldr     ip, =293
    cmp     r7, ip
    beq     expanded_ability_supreme_overlord
    ldr     ip, =294
    cmp     r7, ip
    beq     expanded_ability_costar
    ldr     ip, =295
    cmp     r7, ip
    beq     expanded_ability_toxic_debris
    ldr     ip, =298
    cmp     r7, ip
    beq     expanded_ability_mycelium_might
    ldr     ip, =299
    cmp     r7, ip
    beq     expanded_ability_hospitality
    ldr     ip, =300
    cmp     r7, ip
    beq     expanded_ability_minds_eye
    ldr     ip, =305
    cmp     r7, ip
    beq     expanded_ability_toxic_chain
    ldr     ip, =306
    cmp     r7, ip
    beq     expanded_ability_supersweet_syrup
    ldr     ip, =307
    cmp     r7, ip
    beq     expanded_ability_tera_shift
    ldr     ip, =308
    cmp     r7, ip
    beq     expanded_ability_tera_shell
    ldr     ip, =309
    cmp     r7, ip
    beq     expanded_ability_teraform_zero
    ldr     ip, =310
    cmp     r7, ip
    beq     expanded_ability_poison_puppeteer
    ldr     ip, =311
    cmp     r7, ip
    beq     expanded_ability_piercing_drill
    ldr     ip, =313
    cmp     r7, ip
    beq     finish_ability_event       @ Mega Sol is handled by the weather getter
    ldr     ip, =314
    cmp     r7, ip
    beq     expanded_ability_spicy_spray
    ldr     ip, =315
    cmp     r7, ip
    beq     expanded_ability_eelevate
    b       finish_ability_event
    .ltorg

delegate_to_move_dispatch:
    mov     r0, r4
    mov     r1, r5
    mov     r2, r6
    add     sp, sp, #12
    pop     {r4, r5, r6, r7, r8, r9, r10, r11, lr}
    b       effect_event_dispatch

finish_ability_event:
    mov     r0, #0
    add     sp, sp, #12
    pop     {r4, r5, r6, r7, r8, r9, r10, r11, pc}
