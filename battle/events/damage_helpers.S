damage_move_parent_dispatch:
    mov     r0, r4
    mov     r1, r5
    mov     r2, r6
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, r8, r9, r10, r11, lr}
    b       terrain_event_dispatch

finish_damage_move_event:
    mov     r0, #0
damage_move_dispatch_done:
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, r8, r9, r10, r11, pc}

double_move_power:
    mov     r0, #EVAR_WAZA_POWER_RATIO
    mov     r1, #0x2000
    b       SCALE_EVENT_FIELD

damage_move_push_target_cure:
    push    {r4, lr}
    mov     r0, #EVAR_TARGET_POKECNT
    bl      READ_EVENT_FIELD
    movs    r9, r0
    beq     3f
    mov     r0, r5
    mov     r1, #HANDEX_CURE_SICK
    mov     r2, r8
    bl      BEGIN_BATTLE_EFFECT
    mov     r11, r0
    mov     r0, #WAZASICK_EX_POKEFULL
    strb    r0, [r11, #4]
    strb    r9, [r11, #17]
    mov     r10, #0
1:
    add     r0, r10, #EVAR_POKEID_TARGET1
    bl      READ_EVENT_FIELD
    add     r1, r11, r10
    strb    r0, [r1, #5]
    add     r10, r10, #1
    cmp     r10, r9
    blo     1b
    mov     r0, r5
    mov     r1, r11
    bl      COMMIT_BATTLE_EFFECT
3:
    pop     {r4, pc}

    .ltorg
.size damage_event_dispatch, . - damage_event_dispatch
