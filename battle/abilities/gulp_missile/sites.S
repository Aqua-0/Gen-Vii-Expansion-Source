.section .p1113ec,"ax"
@ Gulp Missile read prey
ldr r10,[r4,#28]
.section .p111430,"ax"
@ Gulp Missile damage layout
bl gulp_damage
.section .p111480,"ax"
@ Gulp Missile consume prey
str r2,[r4,#28]
.section .p111488,"ax"
@ Gulp Missile execute-done owner
bl PATCH_EVENT_BATTLER_IS_MOVE_USER
.section .p1114cc,"ax"
@ Gulp Missile prevent reloading
ldr r0,[r4,#28]
.section .p11150c,"ax"
@ Gulp Missile store prey
str r2,[r4,#28]
