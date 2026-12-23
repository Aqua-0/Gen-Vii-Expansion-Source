/* The word at +0x20 is a bit per reflected stat. A new action clears it.
 * Changing source at +0x24 starts a fresh mask.
 */
reset_mirror_armor_history:
    cmp r6,#1
    moveq r0,#0
    streq r0,[r4,#0x20]
    cmp r6,#114
    b BATTLE_TARGET_111338
check_mirror_armor_reflection:
    cmp r0,#0
    beq PATCH_FINISH_ABILITY_EVENT
    cmp r11,#7
    bhi PATCH_FINISH_ABILITY_EVENT
    add r1,r9,#1
    ldr r2,[r4,#0x24]
    cmp r2,r1
    str r1,[r4,#0x24]
    ldreq r2,[r4,#0x20]
    movne r2,#0
    mov r3,#1
    tst r2,r3,lsl r11
    bne PATCH_FINISH_ABILITY_EVENT
    orr r2,r2,r3,lsl r11
    str r2,[r4,#0x20]
    mov r0,r5
    b BATTLE_TARGET_111398
