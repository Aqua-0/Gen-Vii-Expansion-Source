/* Triple Axel accepts phases 0 through 2. Meteor Beam uses separate charge and
 * attack sequences. Unmatched phases continue to the next selector.
 */
.syntax unified
.arm
.text
.global select_triple_axel_and_glacial_lance_sequence
select_triple_axel_and_glacial_lance_sequence:
 ldr ip,=813  @ Triple Axel
 cmp r1,ip
 bne glacial
 cmp r2,#2
 ldrls r0,=1240
 bxls lr
 b fallback
glacial:
 ldr ip,=824  @ Glacial Lance
 cmp r1,ip
 bne meteor
 cmp r2,#0
 ldreq r0,=1241
 bxeq lr
 b fallback
meteor:
 ldr ip,=800  @ Meteor Beam
 cmp r1,ip
 bne fallback
 cmp r2,#0
 ldreq r0,=1242
 bxeq lr
 cmp r2,#1
 ldreq r0,=1243
 bxeq lr
fallback:
 b PATCH_SELECT_SCORCHING_SANDS_AND_FLIP_TURN_SEQUENCE
.ltorg
