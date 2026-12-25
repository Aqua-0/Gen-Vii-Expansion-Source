
.arm
.ltorg
/* The original refresh indexes a 72-element stack array by row ID.
   Drop our suffix first. Preserve the order of surviving game rows. */
status_prune:
    ldr r0,[r4,#4]
1:  cmp r0,#0
    bxeq lr
    sub r1,r0,#1
    add r2,r4,r1,lsl #5
    ldr r2,[r2,#12]
    cmp r2,#72
    bxlo lr
    str r1,[r4,#4]
    mov r0,r1
    b 1b

status_append:
    cmp r4,#0
    beq status_done
    ldr r5,[sp,#1796]
    ldrh r0,[r5,#16]
    cmp r0,#0
    beq status_done
    ldrb r6,[r5,#25]
    mov r9,#0
    /* Dragon Cheer writes pure crit rank. Keep the native Focus Energy
       row if present, and avoid claiming the source of other boosts. */
    ldrb r0,[r5,#571]
    cmp r0,#1
    blo status_list
    cmp r0,#4
    bhi status_list
    ldr r1,[r4,#4]
1:  cmp r1,#0
    beq 2f
    sub r1,r1,#1
    add r2,r4,r1,lsl #5
    ldr r2,[r2,#16]
    cmp r2,#22
    bne 1b
    b status_list
2:  mov r0,#22
    mov r1,#0
    bl status_add
status_list:
    /* Mirror the expansion selector's previous original move and Z exception. */
    mov r0,r5
    bl LAST_MOVE_WAS_Z_MOVE
    cmp r0,#0
    bne status_factors
    mov r0,r5
    bl READ_PREVIOUS_BASE_MOVE
    ldr ip,=893
    cmp r0,ip
    moveq r0,#196
    beq status_blocked
    add ip,ip,#8
    cmp r0,ip
    bne status_factors
    mov r0,#198
status_blocked:
    mov r1,#0
    bl status_add
status_factors:
1:  adr r0,1b
    ldr r1,=1b - STATUS_FACTOR_POINTER
    sub r0,r0,r1
    ldr r0,[r0]
    cmp r0,#0
    beq status_done
    ldr r7,[r0,#4]
    mov r8,#256
status_loop:
    cmp r7,#0
    beq status_done
    ldrb r2,[r7,#16]
    ldrh r3,[r7,#56]
    ldrb ip,[r7,#58]
    mov r1,#0
    cmp r2,#4
    beq status_drive
    cmp r2,#0
    bne status_next
    cmp ip,r6
    bne status_target
    ldr ip,=TAR_STATE
    cmp r3,ip
    moveq r0,#162
    beq status_emit
    ldr ip,=0xf360
    cmp r3,ip
    moveq r0,#158
    beq status_emit
    ldr ip,=862
    cmp r3,ip
    bne 1f
    ldr ip,[r7,#28]
    cmp ip,#1
    moveq r0,#188
    beq status_emit
    b status_next
1:  cmp r3,#748
    bne status_target
    ldr ip,[r7,#28]
    cmp ip,#1
    moveq r0,#166
    beq status_emit
    b status_next
status_target:
    ldr ip,[r7,#28]
    cmp ip,r6
    bne status_next
    ldr ip,[r7,#32]
    cmp ip,#0
    beq status_next
    ldr ip,=753
    cmp r3,ip
    moveq r0,#164
    beq status_emit
    ldr ip,=903
    cmp r3,ip
    bne status_next
    ldr r1,[r7,#36]
    sub ip,r1,#1
    cmp ip,#2
    bhi status_next
    mov r0,#160
    b status_emit
status_drive:
    cmp ip,r6
    bne status_next
    /* A Booster may retain its saved stat while Gas blocks the effect. */
    mov r0,r7
    bl PATCH_EXPANDED_ABILITY_GAS_BLOCKS_FACTOR
    cmp r0,#0
    bne status_next
    ldrh r3,[r7,#56]
    mov r1,#0
    ldr ip,=291
    cmp r3,ip
    bne status_charge
    ldr ip,[r7,#28]
    cmp ip,#0
    beq status_next
    ldr ip,[r7,#32]
    sub ip,ip,#1
    cmp ip,#1
    movls r0,#190
    bls status_emit
    b status_next
status_charge:
    ldr ip,=277
    cmp r3,ip
    moveq r0,#192
    beq 1f
    cmp r3,#280
    bne status_boost
    mov r0,#194
1:  ldr ip,[r7,#28]
    cmp ip,#0
    beq status_next
    /* Skip if the game's Charge row already represents this effect. */
    ldr r2,[r4,#4]
2:  cmp r2,#0
    beq status_emit
    sub r2,r2,#1
    add ip,r4,r2,lsl #5
    ldr ip,[ip,#16]
    cmp ip,#56
    beq status_next
    b 2b
status_boost:
    sub r3,r3,#280
    sub r3,r3,#1
    cmp r3,#1
    bhi status_next
    ldr ip,[r7,#32]
    sub ip,ip,#1
    cmp ip,#1
    bhi status_next
    ldr ip,[r7,#28]
    sub ip,ip,#1
    cmp ip,#4
    bhi status_next
    add r0,r3,r3,lsl #2
    add r0,r0,ip
    lsl r0,r0,#1
    add r0,r0,#168
status_emit:
    bl status_add
status_next:
    ldr r7,[r7,#4]
    subs r8,r8,#1
    bne status_loop
status_done:
    add sp,sp,#1024
    b BATTLE_TARGET_06AC14

/* r0 = title, r1 = remaining turns or zero. r9 tracks emitted rows. */
status_add:
    cmp r0,#22
    moveq r2,#21
    subne r2,r0,#158
    lsrne r2,r2,#1
    mov r3,#1
    lsl r3,r3,r2
    tst r9,r3
    bxne lr
    orr r9,r9,r3
    ldr ip,[r4,#4]
    cmp ip,#80
    bxhs lr
    add r3,r4,ip,lsl #5
    add ip,ip,#1
    str ip,[r4,#4]
    add r2,r2,#72
    str r2,[r3,#12]
    str r0,[r3,#16]
    add r0,r0,#1
    str r0,[r3,#20]
    cmp r1,#0
    movne r0,#3
    moveq r0,#0
    strb r0,[r3,#8]
    strb r1,[r3,#24]
    strb r0,[r3,#25]
    bx lr
.ltorg
