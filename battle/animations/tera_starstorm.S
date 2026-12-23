/* Select sequence 1249 only for phase zero of move 906. Other requests
 * continue to the Eternabeam selector.
 */
.syntax unified
.arm
.text
.global select_tera_starstorm_sequence
select_tera_starstorm_sequence:
 cmp r2,#0
 bne fallback
 ldr ip,=906  @ Tera Starstorm
 cmp r1,ip
 ldreq r0,=1249
 bxeq lr
fallback:
 b PATCH_ETERNABEAM_ANIMATION
.ltorg
