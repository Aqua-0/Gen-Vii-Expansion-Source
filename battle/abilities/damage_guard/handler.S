/* Ability 244 takes the sound-move defense path. Delegate all other IDs to the
 * shared Fur Coat and Ice Scales handler.
 */
.section .text.entry_ability_guard, "ax", %progbits
.global entry_ability_guard_handler
.type entry_ability_guard_handler, %function
entry_ability_guard_handler:
    ldrh    ip, [r0, #0x38]
    cmp     ip, #244
    bne     donor_fur_coat_ice_scales

    push    {r4, r5, r6, lr}
    mov     r4, r2
    mov     r0, #EVAR_POKEID_DEF
    bl      READ_EVENT_FIELD
    cmp     r0, r4
    bne     9f
    mov     r0, #EVAR_WAZAID
    bl      READ_EVENT_FIELD
    uxth    r0, r0
    mov     r1, #WAZA_FLAG_SOUND
    bl      CHECK_MOVE_FLAG
    cmp     r0, #0
    beq     9f
    mov     r0, #EVAR_RATIO
    mov     r1, #0x2000
    bl      SCALE_EVENT_FIELD
9:
    pop     {r4, r5, r6, pc}
.size entry_ability_guard_handler, . - entry_ability_guard_handler
