.syntax unified
.arm
.text
.global soul_dance
soul_dance:
 ldr ip,=775  @ Clangorous Soul
 cmp r1,ip
 bne fallback
 cmp r2,#0
 bne fallback
 cmp r0,#0
 beq fallback
 ldrb ip,[r0,#0x20a]
 cmp ip,#6
 bhs fallback
 add ip,r0,ip,lsl #2
 ldr ip,[ip,#0xf0]
 cmp ip,#0
 beq fallback
 push {r3,lr}
 mov r3,ip
 ldr ip,[r3,#0xbc]
 cmp ip,#784
 ldreq ip,[r3,#0xc0]
 cmpeq ip,#0
 pop {r3,lr}
 ldreq r0,=1343
 bxeq lr
fallback:
 b BATTLE_TARGET_118F40
.ltorg
