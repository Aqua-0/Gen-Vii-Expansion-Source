.section .text.ability_dispatch, "ax", %progbits
.global donor_ability_dispatch
.type donor_ability_dispatch, %function
donor_ability_dispatch:
    /* Displaced stock instruction. */
    ldrb    r0, [r8, r4, lsl #3]
    sub     r1, r5, #0x100

    /* Dragonize (312) -> Normalize (96). */
    cmp     r1, #56
    cmpeq   r0, #96
    beq     ABILITY_DISPATCH_CONTINUE

    /* Accepted Steelworker family plus Sharpness (292). */
    cmp     r1, #6
    cmpne   r1, #7
    cmpne   r1, #20
    cmpne   r1, #36
    cmpne   r1, #60
    cmpeq   r0, #200
    beq     ABILITY_DISPATCH_CONTINUE

    /* Ice Scales (246) -> Fur Coat (169). */
    cmp     r5, #246
    cmpeq   r0, #169
    beq     ABILITY_DISPATCH_CONTINUE

    /* Chilling Neigh (264) and Grim Neigh (265) -> Moxie (153). */
    cmp     r1, #8
    cmpne   r1, #9
    cmpeq   r0, #153
    beq     ABILITY_DISPATCH_CONTINUE

    /* Well-Baked Body (273) -> Sap Sipper (157). */
    cmp     r1, #17
    cmpeq   r0, #157
    beq     ABILITY_DISPATCH_CONTINUE

    /* Armor Tail (296) -> Queenly Majesty (214). */
    cmp     r1, #40
    cmpeq   r0, #214
    beq     ABILITY_DISPATCH_CONTINUE

    /* Earth Eater (297) -> Water Absorb (11). */
    cmp     r1, #41
    cmpeq   r0, #11
    beq     ABILITY_DISPATCH_CONTINUE

    /* Steam Engine (243) -> Water Compaction (195). */
    cmp     r5, #243
    cmpeq   r0, #195
    beq     ABILITY_DISPATCH_CONTINUE

    /* Ordinary stock Ability lookup. */
    cmp     r0, r5
    b       ABILITY_DISPATCH_CONTINUE
.size donor_ability_dispatch, . - donor_ability_dispatch
