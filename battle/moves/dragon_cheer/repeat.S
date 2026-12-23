/* r9 holds the target's pure critical rank, independent of items. */
cheer_once:
    cmp r9,#0
    moveq r9,r7
    beq BATTLE_TARGET_116680
    mov r0,r4
    mov r1,#32
    mov r2,r6
    mov r3,#0
    mov ip,#0
    bl PATCH_UNIFIED_QUEUE_MESSAGE
    b BATTLE_TARGET_1166F0
