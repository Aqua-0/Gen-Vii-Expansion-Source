.equ TOXIC_MESSAGE,0x179
.syntax unified
.arm
.section .text.hazard_visuals,"ax"
/* Side-add ABI retained. Padding +5 marks only these three producers;
 * +6 records the hit battler before the event variables are unwound. */
hazard_side_add:
    ldr ip,[sp]
    push {r4,r5,r6,r7,r8,r9,lr}
    sub sp,sp,#4
    mov r4,r0
    mov r5,r1
    mov r6,r2
    mov r7,r3
    mov r8,ip
    ldr r9,[sp,#36]
    mov r1,#28
    mov r2,r5
    bl BEGIN_BATTLE_EFFECT
    strb r7,[r0,#4]
    str r8,[r0,#8]
    str r9,[r0,#12]
    strb r6,[r0,#16]
    mov r8,r0
    mov r1,#0xa7
    strb r1,[r8,#5]
    mov r0,#4
    cmp r7,#7
    moveq r0,#3
    bl READ_EVENT_FIELD
    strb r0,[r8,#6]
    mov r0,#1
    strb r0,[r8,#56]
    add r0,r8,#20
    mov r1,#1
    mov r2,#165
    cmp r7,#8
    moveq r2,#173
    cmp r7,#7
    ldreq r2,=TOXIC_MESSAGE
    bl SET_EFFECT_MESSAGE
    add r0,r8,#20
    mov r1,r6
    bl APPEND_EFFECT_MESSAGE_ARG
    cmp r7,#7
    bne 1f
    add r0,r8,#20
    mov r1,#0
    bl APPEND_EFFECT_MESSAGE_ARG
    add r0,r8,#20
    mov r1,#0
    bl APPEND_EFFECT_MESSAGE_ARG
1:
    mov r0,r4
    mov r1,r8
    bl COMMIT_BATTLE_EFFECT
    add sp,sp,#4
    pop {r4,r5,r6,r7,r8,r9,pc}

/* Replaces the dispatcher BL, leaving the native side-add function intact.
 * Native failure (including layer caps) never emits an animation. */
hazard_execute:
    push {r4,r5,r6,lr}
    sub sp,sp,#8
    mov r4,r0
    mov r5,r1
    bl BATTLE_TARGET_022380
    mov r6,r0
    cmp r0,#0
    beq 9f
    ldrb r0,[r5,#5]
    cmp r0,#0xa7
    bne 9f
    ldrb r0,[r5,#4]
    cmp r0,#6
    blo 9f
    cmp r0,#8
    bhi 9f
    ldrb r1,[r5,#6]
    mov r0,r4
    bl FIND_BATTLER_POSITION
    str r0,[sp,#4]
    ldr r1,[r5]
    mov r1,r1,lsr #8
    and r1,r1,#31
    mov r0,r4
    bl FIND_BATTLER_POSITION
    mov r1,r0
    ldr r2,[sp,#4]
    ldrb r0,[r5,#4]
    mov r3,#191
    cmp r0,#7
    ldreq r3,=390
    cmp r0,#8
    ldreq r3,=446
    mov r0,#0
    str r0,[sp]
    str r0,[sp,#4]
    mov r0,r4
    bl BATTLE_TARGET_01863C
9:
    mov r0,r6
    add sp,sp,#8
    pop {r4,r5,r6,pc}
.ltorg

/* Same successful-hit gate as Ceaseless Edge; return through batch 6. */
hazard_stone_axe:
    cmp r6,#158
    bne PATCH_FINISH_DAMAGE_MOVE_EVENT
    mov r0,#3
    bl READ_EVENT_FIELD
    cmp r0,r8
    bne PATCH_FINISH_DAMAGE_MOVE_EVENT
    mov r0,r8
    bl FIND_BATTLER_TRAINER
    and r2,r0,#1
    eor r2,r2,#1
    sub sp,sp,#8
    mov r0,#1
    str r0,[sp]
    mov r0,#0
    str r0,[sp,#4]
    mov r0,r5
    mov r1,r8
    mov r3,#8
    bl hazard_side_add
    add sp,sp,#8
    b PATCH_FINISH_DAMAGE_MOVE_EVENT
.ltorg
