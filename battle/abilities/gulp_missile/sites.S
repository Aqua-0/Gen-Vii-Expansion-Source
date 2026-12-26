.section .p111430,"ax"
@ Gulp Missile damage layout
bl gulp_damage
.section .p111488,"ax"
@ Gulp Missile execute-done owner
bl PATCH_EVENT_BATTLER_IS_MOVE_USER
