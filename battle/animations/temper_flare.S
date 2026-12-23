.syntax unified
.arm
.text
.global temper_flare_sequence
temper_flare_sequence:
 ldr ip,=915  @ Temper Flare
 cmp r1,ip
 bne fallback
 cmp r2,#0
 bne fallback
 ldr r0,=1237
 bx lr
fallback:
 b PATCH_EFFECT_MOVE_ANIMATION_ALIAS
.ltorg
