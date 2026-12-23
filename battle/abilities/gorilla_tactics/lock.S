.equ REM_EVAR_POKEID, 2
.equ REM_EVAR_ITEM, 49
.equ REM_EVENT_TURN_END, 216
.equ damage_move_selection_gate, PATCH_DAMAGE_MOVE_SELECTION_GATE
.equ effect_is_berry, PATCH_EFFECT_IS_BERRY
.equ queue_stat_change, PATCH_QUEUE_STAT_CHANGE
.equ finish_ability_event, PATCH_FINISH_ABILITY_EVENT
.equ attacker_is_ability_holder, PATCH_ATTACKER_IS_ABILITY_HOLDER
.equ queue_item_activation, PATCH_QUEUE_ITEM_ACTIVATION

.syntax unified
.arm
.section .text.ability_audit,"ax"

/* Native Choice lock state is synchronized to the client. The old attempt
 * rewrote a const WAZAID after selection and could never enforce a lock. */
switch_in_gorilla:
    cmp r6,#39
    beq 1f
    cmp r6,#166
    beq 3f
    cmp r6,#74
    bne finish_ability_event
    b GORILLA_POWER_CONTINUE
1:
    bl attacker_is_ability_holder
    cmp r0,#0
    beq finish_ability_event
    mov r0,#20
    bl READ_EVENT_FIELD
    cmp r0,#0
    cmpne r0,#165
    beq finish_ability_event
    mov r9,r0
    mov r0,r5
    mov r1,r8
    bl LOOK_UP_BATTLER
    mov r1,#28
    bl CHECK_BATTLER_STATUS
    cmp r0,#0
    bne finish_ability_event
    mov r0,r5
    mov r1,#11
    mov r2,r8
    bl BEGIN_BATTLE_EFFECT
    mov r10,r0
    mov r1,#28
    strh r1,[r10,#4]
    mov r1,r9,lsl #14
    orr r1,r1,r8,lsl #3
    orr r1,r1,#1
    str r1,[r10,#8]
    mov r1,#0
    str r1,[r10,#12]
    strb r8,[r10,#20]
    mov r1,#2
    strb r1,[r10,#21]
    mov r0,r5
    mov r1,r10
    bl COMMIT_BATTLE_EFFECT
    b finish_ability_event
3:
    mov r0,#2
    bl READ_EVENT_FIELD
    cmp r0,r8
    bne finish_ability_event
    mov r0,r5
    mov r1,#10
    mov r2,r8
    bl BEGIN_BATTLE_EFFECT
    mov r1,#28
    strb r1,[r0,#4]
    strb r8,[r0,#5]
    mov r1,#1
    strb r1,[r0,#17]
    strb r1,[r0,#18]
    mov r1,r0
    mov r0,r5
    bl COMMIT_BATTLE_EFFECT
    b finish_ability_event

/* r0=bpp,r1=move. Return 1=Gorilla rejects, 0=Gorilla permits,
 * 2=use vanilla item rules. On rejection r1 is the locked move. */
switch_in_gorilla_check:
    push {r4,r5,r6,lr}
    mov r4,r0
    mov r5,r1
    mov r1,#17
    bl READ_BATTLER_FIELD
    cmp r0,#255
    beq 2f
    mov r0,r4
    mov r1,#16
    bl READ_BATTLER_FIELD
    cmp r0,#255
    bne 8f
    /* Suppression disables the ability lock; real Choice items still work. */
    ldrh r0,[r4,#0x12]
    cmp r0,#220
    ldr ip,=287
    cmpne r0,ip
    ldr ip,=297
    cmpne r0,ip
    beq 8f
    b 7f
2:
    cmp r5,#165
    beq 7f
    mov r0,r4
    mov r1,#28
    bl CHECK_BATTLER_STATUS
    cmp r0,#0
    beq 7f
    mov r0,r4
    bl BATTLE_TARGET_0E2680
    mov r6,r0
    cmp r0,#0
    cmpne r0,r5
    beq 7f
    mov r0,r4
    mov r1,r6
    bl BATTLE_TARGET_0875BC
    cmp r0,#0
    beq 7f
    mov r0,#1
    mov r1,r6
    pop {r4,r5,r6,pc}
7:
    mov r0,#0
    pop {r4,r5,r6,pc}
8:
    mov r0,#2
    pop {r4,r5,r6,pc}
.ltorg

/* Client selector entry, preserving the previous Gigaton/Glaive gate. */
switch_in_gorilla_selector:
    push {r0,r1,r2,r3,r4,r5,r6,lr}
    mov r4,r1
    mov r0,r1
    mov r1,r2
    bl switch_in_gorilla_check
    cmp r0,#1
    bne 2f
    mov r6,r1
    ldr r5,[sp,#32]
    cmp r5,#0
    beq 1f
    mov r0,r5
    mov r1,#1
    mov r2,#111
    bl SET_BATTLE_MESSAGE
    mov r0,r5
    ldrb r1,[r4,#0x19]
    bl APPEND_BATTLE_MESSAGE_ARG
    mov r0,r5
    mov r1,r6
    bl APPEND_BATTLE_MESSAGE_ARG
1:
    pop {r0,r1,r2,r3,r4,r5,r6,lr}
    mov r0,#1
    bx lr
2:
    pop {r0,r1,r2,r3,r4,r5,r6,lr}
    b damage_move_selection_gate

/* Gorilla was checked above; do not let a suppressed ability's lingering
 * condition be mistaken for a Choice item. Keep Assault Vest checks. */
switch_in_gorilla_client_item:
    push {r0,r1,r2,r3,ip,lr}
    mov r0,r10
    mov r1,#16
    bl READ_BATTLER_FIELD
    cmp r0,#255
    bne 1f
    mov r0,r10
    mov r1,r5
    bl switch_in_gorilla_check
    cmp r0,#2
    bne 2f
1:
    pop {r0,r1,r2,r3,ip,lr}
    mov r1,#28
    b BATTLE_TARGET_092D18
2:
    pop {r0,r1,r2,r3,ip,lr}
    b BATTLE_TARGET_092DC8

/* The server's inlined Choice check must also enforce the ability during
 * Magic Room/Embargo, which disable items but not Gorilla Tactics. */
switch_in_gorilla_server:
    push {r0,r1,r2,r3,ip,lr}
    mov r0,r7
    mov r1,r8
    bl switch_in_gorilla_check
    cmp r0,#1
    beq 1f
    cmp r0,#0
    beq 2f
    pop {r0,r1,r2,r3,ip,lr}
    cmp r8,#165
    b BATTLE_TARGET_026C50
1:
    pop {r0,r1,r2,r3,ip,lr}
    b BATTLE_TARGET_026CB0
2:
    pop {r0,r1,r2,r3,ip,lr}
    b BATTLE_TARGET_026CB8
