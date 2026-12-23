/* Read the move flag before scaling power. Other ability IDs continue through
 * the existing power handler.
 */
.section .text.entry_ability_power, "ax", %progbits
.global entry_ability_power_handler
.type entry_ability_power_handler, %function
entry_ability_power_handler:
    ldrh    ip, [r0, #0x38]
    cmp     ip, #244
    beq     entry_ability_punk_rock_power
    cmp     ip, #249
    beq     entry_ability_power_spot
    cmp     ip, #252
    beq     entry_ability_steely_spirit
    b       donor_steelworker_sharpness_handler

entry_ability_punk_rock_power:
    push    {r4, r5, r6, lr}
    mov     r4, r2
    mov     r0, #EVAR_POKEID_ATK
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
    ldr     r1, =0x14cd
    bl      SCALE_EVENT_FIELD
9:
    pop     {r4, r5, r6, pc}
