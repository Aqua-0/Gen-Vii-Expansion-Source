/* Skip removal only for a protected target of a contact move. */
drill_gate:
    cmp r0,#0
    beq BATTLE_TARGET_0229CC
    mov r0,r9
    mov r1,#17
    bl READ_BATTLER_FIELD
    sub r0,r0,#256
    cmp r0,#55
    bne BATTLE_TARGET_022984
    ldrb r0,[r5,#8]
    cmp r0,#0
    bne BATTLE_TARGET_02295C
    b BATTLE_TARGET_022984
drill_ratio:
    cmp r6,#91
    bne PATCH_FINISH_ABILITY_EVENT
    bl PATCH_ATTACKER_IS_ABILITY_HOLDER
    cmp r0,#0
    beq PATCH_FINISH_ABILITY_EVENT
    mov r0,#97
    bl READ_EVENT_FIELD
    cmp r0,#0
    beq PATCH_FINISH_ABILITY_EVENT
    mov r0,#4
    bl READ_EVENT_FIELD
    mov r1,r0
    mov r0,r5
    bl LOOK_UP_BATTLER
    mov r1,#7
    bl BATTLE_TARGET_08519C
    cmp r0,#0
    bne BATTLE_TARGET_112928
    b PATCH_FINISH_ABILITY_EVENT
