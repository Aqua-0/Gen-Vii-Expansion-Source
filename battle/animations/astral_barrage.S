/* Only phase zero selects sequence 1250. Pass all other requests to the Tera
 * Starstorm selector.
 */
.syntax unified
.arm
.text
.global select_astral_barrage_sequence
select_astral_barrage_sequence:
 cmp r2,#0
 bne fallback
 ldr ip,=825  @ Astral Barrage
 cmp r1,ip
 ldreq r0,=1250
 bxeq lr
fallback:
 b PATCH_SELECT_TERA_STARSTORM_SEQUENCE
.ltorg
