/* Gulp Missile uses the same compact damage command layout as Bind.
   Keep the correction local to the Gulp Missile producer. */
gulp_damage:
    push {r4-r8,lr}
    mov r4,r0
    mov r5,r1
    mov r6,r2
    mov r7,r3
    mov r2,r5
    mov r1,#6
    bl BEGIN_BATTLE_EFFECT
    mov r1,r0
    mov r0,#0
    strb r0,[r1,#4]
    strh r7,[r1,#6]
    strb r6,[r1,#8]
    strb r5,[r1,#9]
    strh r0,[r1,#10]
    mov r0,r4
    bl COMMIT_BATTLE_EFFECT
    pop {r4-r8,pc}
