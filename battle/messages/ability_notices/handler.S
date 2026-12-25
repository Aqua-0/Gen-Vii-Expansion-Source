/* r5 = battle state, r8 = owner. Native queued commands, never
   client UI calls. The caller's saved LR is restored by its own epilogue. */
.macro window op
    mov r0,r5
    mov r1,#\op
    mov r2,r8
    bl RUN_BATTLE_EFFECT
.endm
.macro line id, who=r8, other=#0, queue=QUEUE_NOTICE
    mov r0,r5
    ldr r1,=msg_\id
    mov r2,\who
    mov r3,\other
    mov ip,#0
    bl \queue
.endm
/* Inside existing successful activation windows, before mechanics. */
notice_delegate:
    sub ip,r7,#256
    cmp ip,#21
    beq notice_charge
    cmp ip,#24
    beq notice_charge
    cmp ip,#23
    beq notice_pair
    cmp ip,#37
    beq notice_fallen
    cmp ip,#50
    beq notice_aroma
    sub ip,ip,#28
    cmp ip,#3
    bhi notice_resume
    ldr r1,=msg_WazawaiNoUtsuwa
    add r1,r1,ip,lsl #2
    mov r0,r5
    mov r2,r8
    mov r3,#0
    mov ip,#0
    bl PATCH_UNIFIED_QUEUE_MESSAGE
    b notice_resume
notice_pair:
    line ShireiTou,r8,r9
    b notice_resume
notice_fallen:
    line SouDaisho
    b notice_resume
notice_aroma:
    line kanronamitu
    b notice_resume
notice_charge:
    mov r0,#18
    bl READ_EVENT_FIELD
    mov r3,r0
    line KazeUkeHatsuden,r8,r3
notice_resume:
    mov r0,r4
    b BATTLE_TARGET_11491C
notice_shell:
    line terasushell
    mov r0,r5
    b BATTLE_TARGET_112864
notice_syrup:
    ldr r2,[r4,#28]
    line MitsuMamire,r2
    b PATCH_RUNTIME_POST_HIT_SUPPRESS
notice_cud:
    push {r0-r3}
    window 1
    pop {r0-r3}
    bl PATCH_QUEUE_ITEM_ACTIVATION
    window 2
    b BATTLE_TARGET_117DCC
notice_tea:
    push {r0-r3}
    window 1
    pop {r0-r3}
    bl PATCH_QUEUE_HP_CHANGE
    line MotenashiNoKokoro,r8,r9,QUEUE_NOTICE_PAIR
    window 2
    b BATTLE_TARGET_1125C0
/* Post-use event, once per berry. No window from power or AI probes. */
notice_ripen:
    cmp r6,#174
    bne PATCH_FINISH_ABILITY_EVENT
    bl PATCH_EVENT_BATTLER_IS_ABILITY_HOLDER
    cmp r0,#0
    beq PATCH_FINISH_ABILITY_EVENT
    mov r0,#49
    bl READ_EVENT_FIELD
    cmp r0,#154
    blo PATCH_FINISH_ABILITY_EVENT
    cmp r0,#155
    bls notice_berry
    cmp r0,#158
    blo PATCH_FINISH_ABILITY_EVENT
    cmp r0,#163
    bls notice_berry
    cmp r0,#184
    blo PATCH_FINISH_ABILITY_EVENT
    cmp r0,#205
    bls notice_berry
    cmp r0,#207
    beq notice_berry
    cmp r0,#208
    blo PATCH_FINISH_ABILITY_EVENT
    cmp r0,#210
    beq PATCH_FINISH_ABILITY_EVENT
    cmp r0,#212
    bls notice_berry
    sub r0,r0,#684
    sub r0,r0,#2
    cmp r0,#2
    bhi PATCH_FINISH_ABILITY_EVENT
notice_berry:
    window 1
    window 2
    b PATCH_FINISH_ABILITY_EVENT
/* One pending return per actual Normal -> Hero transition. Bit 15 in
   the form flags at BPP+28 is padding in this layout. */
notice_mark_hero:
    ldrb ip,[r9,#29]
    orr ip,ip,#128
    strb ip,[r9,#29]
    bl PATCH_QUEUE_FORM_CHANGE
    b BATTLE_TARGET_111E88
notice_hero:
    cmp r6,#109
    bne 1f
    bl PATCH_EVENT_BATTLER_IS_ABILITY_HOLDER
    cmp r0,#0
    beq PATCH_FINISH_ABILITY_EVENT
    mov r0,r5
    mov r1,r8
    bl LOOK_UP_BATTLER
    ldrh r1,[r0,#12]
    cmp r1,#964
    bne PATCH_FINISH_ABILITY_EVENT
    ldrb r1,[r0,#29]
    tst r1,#128
    beq PATCH_FINISH_ABILITY_EVENT
    bic r1,r1,#128
    strb r1,[r0,#29]
    ldrb r1,[r0,#569]
    cmp r1,#1
    bne PATCH_FINISH_ABILITY_EVENT
    window 1
    line MightyChange
    window 2
    b PATCH_FINISH_ABILITY_EVENT
1:  cmp r6,#106
    b BATTLE_TARGET_111E30
notice_sun:
    mov r0,r5
    bl READ_WEATHER
    cmp r0,#1
    beq 1f
    mov r0,r5
    mov r1,r8
    mov r2,#1
    bl PATCH_QUEUE_WEATHER_CHANGE
    line HihiironoKodo,r8,#0,QUEUE_NOTICE_PAIR
    b PATCH_FINISH_ABILITY_EVENT
1:  window 1
    line HihiironoKodo2
    window 2
    b PATCH_FINISH_ABILITY_EVENT
notice_terrain:
    mov r0,r5
    bl READ_TERRAIN
    cmp r0,#3
    beq 1f
    mov r0,r5
    mov r1,r8
    mov r2,#3
    bl PATCH_QUEUE_TERRAIN_CHANGE
    line HydroEngine,r8,#0,QUEUE_NOTICE_PAIR
    b PATCH_FINISH_ABILITY_EVENT
1:  window 1
    line HydroEngine2
    window 2
    b PATCH_FINISH_ABILITY_EVENT
/* Use one explicit banner across both removals. Keep native flags for weather setters. */
notice_clear:
    mov r0,r5
    bl READ_WEATHER
    cmp r0,#0
    mov r0,r5
    bne notice_clear_weather
    bl READ_TERRAIN
    cmp r0,#0
    beq PATCH_FINISH_ABILITY_EVENT
    window 1
notice_clear_terrain:
    mov r0,r5
    mov r1,r8
    bl PATCH_QUEUE_TERRAIN_REMOVAL
    window 2
    b PATCH_FINISH_ABILITY_EVENT
notice_clear_weather:
    window 1
    mov r0,r5
    mov r1,r8
    mov r2,#0
    bl PATCH_QUEUE_WEATHER_CHANGE
    b notice_clear_terrain
notice_weather_flag:
    cmp r6,#0
    orrne r0,r0,#0x800000
    b BATTLE_TARGET_113320
.ltorg
