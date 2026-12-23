unified_effect_push_remove_item:
    push    {r4, r5, r6, r7, r8, lr}
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r0, r4
    mov     r1, #FINAL_HANDEX_SET_ITEM
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r1, r0
    mov     r0, #0
    strh    r0, [r1, #4]
    strb    r6, [r1, #6]
    strb    r0, [r1, #7]
    strb    r0, [r1, #8]
    strb    r0, [r1, #9]
    strb    r0, [r1, #10]
    mov r8,r1
    mov r0,r4
    mov r1,r6
    bl LOOK_UP_BATTLER
    ldrh r7,[r0,#FINAL_BPP_ITEM]
    mov r1,r8
    mov r8,r1
    add r0,r8,#12
    ldr r1,=MSG_corrode
    mov r2,r5
    mov r3,r6
    mov ip,r7
    bl unified_init_message
    mov r1,r8
    mov     r0, r4
    bl      COMMIT_BATTLE_EFFECT
    pop     {r4, r5, r6, r7, r8, pc}



.ltorg
