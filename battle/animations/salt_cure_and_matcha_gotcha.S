.syntax unified
.arm
.text
.global select_salt_cure_and_matcha_gotcha_sequence
select_salt_cure_and_matcha_gotcha_sequence:
 cmp r2,#0
 bne fallback
 ldr ip,=864  @ Salt Cure
 cmp r1,ip
 ldreq r0,=1244
 bxeq lr
 ldr ip,=902  @ Matcha Gotcha
 cmp r1,ip
 ldreq r0,=1245
 bxeq lr
fallback:
 b PATCH_SELECT_TRIPLE_AXEL_AND_GLACIAL_LANCE_SEQUENCE
@ Salt Cure residual damage. The effect loader adds 768 + 33 to 445, selecting a088 member 1246.
salt_effect_id:
 mov r0,#256
 add r0,r0,#189
 b BATTLE_TARGET_117624
salt_effect_gate:
 ldr ip,=445
 cmp r0,ip
 beq BATTLE_TARGET_07A474
 cmp r0,#126
 b BATTLE_TARGET_07A470
.ltorg
