/* Route move 751 through its parameter check. The same dispatcher also
 * handles ability 319 before handing unrelated factors to the parent.
 */
turn_darts_registration:
    ldr ip,=751
    cmp r5,ip
    bne 1f
    ldr ip,=487
    cmp r1,ip
    b DARTS_REGISTRATION_RESUME
1:  ldr ip,=746
    b OTHER_MOVE_REGISTRATION_RESUME
    .ltorg

check_extended_ability_id:
    ldr ip,=319
    cmp r0,ip
    moveq r0,#1
    bxeq lr
    sub r0,r0,#234
    b ABILITY_ID_CHECK_RESUME
dispatch_dragon_darts_or_delegate:
    ldrb ip,[r0,#0x10]
    cmp ip,#0
    bne 1f
    ldrh ip,[r0,#0x38]
    sub ip,ip,#512
    cmp ip,#239
    bne 1f
    cmp r2,#45
    beq turn_darts_param
    mov r0,#0
    bx lr
1:  ldrb ip,[r0,#0x10]
    cmp ip,#4
    bne turn_dispatch_parent
    ldrh ip,[r0,#0x38]
    sub ip,ip,#256
    cmp ip,#63
    bne turn_dispatch_parent
    push {r4,lr}
    ldrb r4,[r0,#0x3a]
    cmp r2,#91
    bne 9f
    mov r0,#4
    bl READ_EVENT_FIELD
    cmp r0,r4
    bne 9f
    mov r0,#97
    bl READ_EVENT_FIELD
    cmp r0,#0
    beq 9f
    mov r0,#57
    mov r1,#0x800
    bl SCALE_EVENT_FIELD
9:  mov r0,#0
    pop {r4,pc}
turn_darts_param:
    push {r4,lr}
    ldrb r4,[r0,#0x3a]
    mov r0,#2
    bl READ_EVENT_FIELD
    cmp r0,r4
    bne 8f
    mov r0,#31
    mov r1,#5
    bl WRITE_EVENT_FIELD
8:  mov r0,#0
    pop {r4,pc}
turn_dispatch_parent:
    push {r4,r5,r6,r7,r8,r9,r10,r11,lr}
    b PARENT_DISPATCH_RESUME
