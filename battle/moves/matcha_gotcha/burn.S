.syntax unified
.arm
.section .text.matcha_entry, "ax", %progbits
    b matcha_secondary_category

.section .text.matcha_gate, "ax", %progbits
matcha_secondary_category:
    /* At the native post-drain secondary-effect switch only:
     * r5 = WAZAPARAM, r0 = category. Preserve stored CATEGORY_DRAIN (8).
     * Let move 902 enter CATEGORY_DAMAGE_SICK (4) for this one check.
     * Original move ID reaches the stock event-123 / perOccur / immunity path.
     */
    ldrh ip, [r5]
    sub ip, ip, #896
    cmp ip, #6
    moveq r0, #4
    cmp r0, #4              /* displaced instruction */
    b BATTLE_TARGET_023F68
