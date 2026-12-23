/* Keep the selected stat and activation source across field changes. Item
 * activation and field activation share the announcement path.
 */
unified_expanded_ability_drive_activate:
    push    {r4, r5, r6, r7, r8, r9, r10, lr}
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    bl      expanded_ability_highest_stat
    mov     r8, r0
    str     r8, [r6, #0x1c]
    str     r7, [r6, #0x20]
    mov     r0, #0
    str     r0, [r6, #0x24]

    mov     r0, r4
    mov     r1, #HANDEX_TOKWIN_IN
    mov     r2, r5
    bl      RUN_BATTLE_EFFECT
    mov     r0, r4
    mov     r1, #HANDEX_TOKWIN_OUT
    mov     r2, r5
    bl      RUN_BATTLE_EFFECT

    ldrh r9,[r6,#0x38]
    ldr ip,=281
    cmp r9,ip
    ldreq r1,=MSG_proto_sun
    ldrne r1,=MSG_quark_terrain
    cmp r7,#REM_DRIVE_SOURCE_BOOSTER
    bne 90f
    cmp r9,ip
    ldreq r1,=MSG_proto_item
    ldrne r1,=MSG_quark_item
90:
    mov r0,r4
    mov r2,r5
    mov r3,#0
    mov ip,#0
    bl unified_queue_message
    ldr r1,=MSG_up_atk
    sub r0,r8,#1
    add r1,r1,r0,lsl #2
    mov r0,r4
    mov r2,r5
    mov r3,#0
    mov ip,#0
    bl unified_queue_message
    cmp     r7, #REM_DRIVE_SOURCE_BOOSTER
    bne     1f
    mov     r0, r4
    mov     r1, r5
    mov     r2, r5
    mov     r3, #0
    bl      expanded_ability_push_set_item
1:
    mov     r0, r8
    pop     {r4, r5, r6, r7, r8, r9, r10, pc}


.ltorg

.ltorg

unified_expanded_ability_drive_reconcile:
    push    {r4, r5, r6, r7, r8, r9, r10, lr}
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    ldr     r8, [r7, #0x20]
    cmp     r8, #REM_DRIVE_SOURCE_BOOSTER
    beq     8f

    ldr     r9, [r7, #0x24]
    mov     r0, #0
    str     r0, [r7, #0x24]
    cmp     r9, #0
    beq     1f
    cmp     r8, #REM_DRIVE_SOURCE_FIELD
    moveq   r8, #REM_DRIVE_SOURCE_NONE
1:

    mov     r0, r4
    mov     r1, r5
    bl      expanded_ability_drive_field_active
    cmp     r0, #0
    beq     2f
    cmp     r8, #REM_DRIVE_SOURCE_FIELD
    beq     8f
    mov     r0, r4
    mov     r1, r6
    mov     r2, r7
    mov     r3, #REM_DRIVE_SOURCE_FIELD
    bl      expanded_ability_drive_activate
    pop     {r4, r5, r6, r7, r8, r9, r10, pc}

2:
    cmp r8,#REM_DRIVE_SOURCE_FIELD
    bne 90f
    ldr ip,=281
    cmp r5,ip
    ldreq r1,=MSG_proto_end
    ldrne r1,=MSG_quark_end
    mov r0,r4
    mov r2,r6
    mov r3,#0
    mov ip,#0
    bl unified_queue_message
90:
    mov     r0, #REM_DRIVE_SOURCE_NONE
    str     r0, [r7, #0x1c]
    str     r0, [r7, #0x20]
    mov     r8, r0
    mov     r0, r4
    mov     r1, r6
    bl      LOOK_UP_BATTLER
    ldrh    r0, [r0, #FINAL_BPP_ITEM]
    ldr     ip, =REM_ITEM_BOOSTER_ENERGY
    cmp     r0, ip
    bne     8f
    mov     r0, r4
    mov     r1, r6
    mov     r2, r7
    mov     r3, #REM_DRIVE_SOURCE_BOOSTER
    bl      expanded_ability_drive_activate
    pop     {r4, r5, r6, r7, r8, r9, r10, pc}

8:
    mov     r0, #0
    str     r0, [r7, #0x24]
    ldr     r0, [r7, #0x1c]
    pop     {r4, r5, r6, r7, r8, r9, r10, pc}




.ltorg

.ltorg
