.syntax unified
.arm
.section .text.salt_visual,"ax"
/* r0=flow, r1=the completed Salt Cure damage command. Retail Bind uses
 * effect 76 for Sand Tomb (move 328), flags bit 1, and BTL_POS_NULL=4.
 * Attach to the damage itself so native eligibility/KO handling controls it. */
salt_cure_visual:
    push {r4,r5,r6,lr}
    mov r4,r0
    mov r5,r1
    ldrb r1,[r5,#8]
    bl FIND_BATTLER_POSITION
    strb r0,[r5,#14]
    mov r0,#4
    strb r0,[r5,#15]
    mov r0,#76
    strh r0,[r5,#12]
    ldrb r0,[r5,#10]
    orr r0,r0,#2
    strb r0,[r5,#10]
    mov r0,r4
    mov r1,r5
    pop {r4,r5,r6,lr}
    b COMMIT_BATTLE_EFFECT
