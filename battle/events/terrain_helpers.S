field_move_allow:
    mov     r0, #1
    b       field_move_dispatch_done
finish_field_move_event:
    mov     r0, #0
field_move_dispatch_done:
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, r8, r9, r10, r11, pc}

/* Return the active terrain, or zero when the specified Pokémon is floating. */
field_move_ground_if_grounded:
    push    {r4, r5, r6, lr}
    mov     r4, r0
    mov     r5, r1
    bl      READ_TERRAIN
    movs    r6, r0
    beq     1f
    mov     r0, r4
    mov     r1, r5
    bl      IS_AIRBORNE
    cmp     r0, #0
    moveq   r0, r6
    movne   r0, #0
1:
    pop     {r4, r5, r6, pc}

field_move_mul_1_5:
    mov     r0, #EVAR_WAZA_POWER_RATIO
    mov     r1, #0x1800
    b       SCALE_EVENT_FIELD

field_move_mul_2:
    mov     r0, #EVAR_WAZA_POWER_RATIO
    mov     r1, #0x2000
    b       SCALE_EVENT_FIELD

field_move_push_hail:
    push    {r4, lr}
    mov     r0, #EVAR_POKEID_ATK
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     1f
    mov     r0, r5
    mov     r1, #HANDEX_CHANGE_WEATHER
    mov     r2, r8
    bl      BEGIN_BATTLE_EFFECT
    mov     r1, r0
    mov     r0, #WEATHER_HAIL
    strb    r0, [r1, #4]
    mov     r0, #5
    strb    r0, [r1, #5]
    mov     r0, #0
    strb    r0, [r1, #6]
    strb    r0, [r1, #7]
    mov     r0, r5
    bl      COMMIT_BATTLE_EFFECT
1:
    pop     {r4, pc}

field_move_push_spatk:
    push    {r4, lr}
    mov     r0, #EVAR_POKEID_ATK
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     1f
    mov     r0, r5
    mov     r1, #HANDEX_RANK_EFFECT
    mov     r2, r8
    bl      BEGIN_BATTLE_EFFECT
    mov     r1, r0
    mov     r0, #RANKEFF_SP_ATTACK
    strb    r0, [r1, #4]
    strb    r8, [r1, #12]
    mov     r0, #1
    strb    r0, [r1, #16]
    strb    r0, [r1, #17]
    mov     r0, #6                 /* fAlmost | fWazaEffect */
    strb    r0, [r1, #18]
    mov     r0, r5
    bl      COMMIT_BATTLE_EFFECT
1:
    pop     {r4, pc}

field_move_push_scale_shot_ranks:
    push    {r4, lr}

    /* Defense -1. */
    mov     r0, r5
    mov     r1, #HANDEX_RANK_EFFECT
    mov     r2, r8
    bl      BEGIN_BATTLE_EFFECT
    mov     r1, r0
    mov     r0, #RANKEFF_DEFENSE
    strb    r0, [r1, #4]
    strb    r8, [r1, #12]
    mov     r0, #1
    strb    r0, [r1, #16]
    mov     r0, #0xff
    strb    r0, [r1, #17]
    mov     r0, #6                 /* fAlmost | fWazaEffect */
    strb    r0, [r1, #18]
    mov     r0, r5
    bl      COMMIT_BATTLE_EFFECT

    /* Speed +1. */
    mov     r0, r5
    mov     r1, #HANDEX_RANK_EFFECT
    mov     r2, r8
    bl      BEGIN_BATTLE_EFFECT
    mov     r1, r0
    mov     r0, #RANKEFF_AGILITY
    strb    r0, [r1, #4]
    strb    r8, [r1, #12]
    mov     r0, #1
    strb    r0, [r1, #16]
    strb    r0, [r1, #17]
    mov     r0, #6                 /* fAlmost | fWazaEffect */
    strb    r0, [r1, #18]
    mov     r0, r5
    bl      COMMIT_BATTLE_EFFECT

    pop     {r4, pc}

    .ltorg
.size terrain_event_dispatch, . - terrain_event_dispatch

/* Keep the fixed dispatch slots intact. Grassy Glide already supplies
 * battle state in r0. Its factor's owner is the attacker in r8. */
field_move_user_terrain:
    mov     r1, r8
    b       field_move_ground_if_grounded
