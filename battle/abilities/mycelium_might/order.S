/* Move priority (17) supplies attacker and move. Special priority (15)
   supplies only battler and bracket. Preserve the existing bypass callback. */
mycelium_choose:
    cmp r6,#17
    beq mycelium_record
    cmp r6,#15
    b BATTLE_TARGET_112484
mycelium_record:
    mov r0,#3
    bl READ_EVENT_FIELD
    cmp r0,r8
    bne PATCH_FINISH_ABILITY_EVENT
    mov r0,#18
    bl READ_EVENT_FIELD
    mov r1,#2
    bl READ_MOVE_FIELD
    cmp r0,#0
    moveq r0,#1
    movne r0,#0
    str r0,[r4,#32]
    b PATCH_FINISH_ABILITY_EVENT
mycelium_order:
    ldr r0,[r4,#32]
    cmp r0,#1
    bne PATCH_FINISH_ABILITY_EVENT
    b BATTLE_TARGET_1124C8
