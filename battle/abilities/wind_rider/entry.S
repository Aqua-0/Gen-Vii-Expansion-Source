/* Wind Rider also activates when entering/obtaining the ability in Tailwind. */
switch_in_wind_rider:
    cmp r6,#109
    cmpne r6,#167
    beq 1f
    cmp r6,#58
    b WIND_RIDER_CONTINUE
1:
    mov r0,#2
    bl READ_EVENT_FIELD
    cmp r0,r8
    bne finish_ability_event
    mov r0,r8
    bl FIND_BATTLER_TRAINER
    and r1,r0,#1
    ldr r0,[r5,#8]
    mov r2,#4
    bl BATTLE_TARGET_045614
    cmp r0,#0
    beq finish_ability_event
    ldr r0,[r0,#20]
    cmp r0,#0
    beq finish_ability_event
    mov r0,r5
    mov r1,r8
    mov r2,r8
    mov r3,#1
    bl queue_stat_change
    b finish_ability_event
