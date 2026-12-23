/* Walk the factor list for an existing mark on this battler before allocating
 * another.
 */
tar_attach:
    mov r1,r4
1:  ldr r0,[r1]
    cmp r0,#0
    movne r1,r0
    bne 1b
2:  ldrb r0,[r1,#16]
    cmp r0,#0
    bne 3f
    ldrh r0,[r1,#56]
    ldr ip,=TAR_STATE
    cmp r0,ip
    ldrbeq r0,[r1,#58]
    cmpeq r0,r9
    beq 4f
3:  ldr r1,[r1,#4]
    cmp r1,#0
    bne 2b
    sub sp,sp,#16
    str r9,[sp]
    ldr r0,[r4,#8]
    str r0,[sp,#4]
    ldrb r0,[r4,#26]
    str r0,[sp,#8]
    mov r0,#0
    str r0,[sp,#12]
    ldr r3,[r4,#20]
    bic r3,r3,#0xff000000
    mov r2,#0
    ldr r1,=TAR_STATE
    bl REGISTER_BATTLE_FACTOR
    add sp,sp,#16
4:  b BATTLE_TARGET_11A088
tar_event:
    ldrb r8,[r4,#58]
    ldr ip,=TAR_STATE
    cmp r7,ip
    bne BATTLE_TARGET_102330
    cmp r6,#71
    bne PATCH_FINISH_MOVE_EVENT
    mov r0,#4
    bl READ_EVENT_FIELD
    cmp r0,r8
    bne PATCH_FINISH_MOVE_EVENT
    b BATTLE_TARGET_11A030
