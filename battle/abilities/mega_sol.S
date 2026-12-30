@ The retail weather entry is a tail branch. Only move callbacks in
@ this range have checked the user and kept its battler ID in r4.
.pushsection .move_weather_entry,"ax"
    b       callback_weather
.popsection

callback_weather:
    adr     r2, callback_weather
    ldr     r3, =callback_weather - FIRST_MOVE_WEATHER_RETURN
    sub     r2, r2, r3
    sub     r2, lr, r2
    ldr     r3, =MOVE_WEATHER_SPAN
    cmp     r2, r3
    bhi     effective_weather
    mov     r1, r4

@ r0 = battle state, r1 = user ID. Keep passive and field weather intact.
move_weather:
    cmp     r1, #24
    bhs     effective_weather
    push    {r4, lr}
    mov     r4, r0
    bl      LOOK_UP_BATTLER
    cmp     r0, #0
    movne   r1, #FINAL_BPP_ABILITY_EFFECTIVE
    blne    READ_BATTLER_FIELD
    ldr     ip, =313
    cmp     r0, ip
    moveq   r0, #1                  @ ordinary sunlight
    popeq   {r4, pc}
    mov     r0, r4
    pop     {r4, lr}
    b       effective_weather
move_weather_r8:
    mov     r1, r8
    b       move_weather

@ Move callbacks that also respect Utility Umbrella.
holder_move_weather:
    push    {r4, lr}
    mov     r1, r4
    bl      move_weather
    b       filter_holder_weather
    .ltorg
