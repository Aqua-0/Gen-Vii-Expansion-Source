.syntax unified
.arm
.text
.global select_scorching_sands_and_flip_turn_sequence
select_scorching_sands_and_flip_turn_sequence:
 cmp r2,#0
 bne fallback
 ldr ip,=815  @ Scorching Sands
 cmp r1,ip
 ldreq r0,=1238
 bxeq lr
 ldr ip,=812  @ Flip Turn
 cmp r1,ip
 ldreq r0,=1239
 bxeq lr
fallback:
 b PATCH_TEMPER_FLARE_SEQUENCE
.ltorg
