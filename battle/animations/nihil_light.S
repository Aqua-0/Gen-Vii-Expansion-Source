.syntax unified
.arm
.text
.global nihil_light_selector
nihil_light_selector:
 cmp r2,#0
 bne fallback
 ldr ip,=920  @ Nihil Light
 cmp r1,ip
 ldreq r0,=1247
 bxeq lr
fallback:
 b PATCH_SELECT_SALT_CURE_AND_MATCHA_GOTCHA_SEQUENCE
.ltorg
