/* Return true for move 902. Other moves replay the displaced register save and
 * continue through the retail eligibility check.
 */
/* Native Sheer Force eligibility is shared by power and secondaries. */
check_matcha_gotcha_secondary:
    ldr ip,=902
    cmp r0,ip
    moveq r0,#1
    bxeq lr
    push {r3-r7,lr}
    b BATTLE_TARGET_05F2C0
