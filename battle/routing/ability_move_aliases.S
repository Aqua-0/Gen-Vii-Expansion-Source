.syntax unified
.arm

/*
 * Cumulative Battle.cro mechanics Ability batch 4.
 *
 * This retains every accepted batch-3 route and adds:
 *   243 Steam Engine    -> Water Compaction registration, Fire/Water hit
 *                          raises Speed by six stages
 *   273 Well-Baked Body -> Sap Sipper registration, Fire immunity and
 *                          Defense +2
 *   292 Sharpness       -> Steelworker registration, slicing moves x1.5
 */

.macro MOVE_ALIAS move_id, donor_id
    ldr     r0, =\move_id
    cmp     r1, r0
    ldreq   r1, =\donor_id
.endm

.section .text.move_alias, "ax", %progbits
.global donor_move_animation_alias
.type donor_move_animation_alias, %function
donor_move_animation_alias:

    MOVE_ALIAS 742, 544
    MOVE_ALIAS 744, 406
    MOVE_ALIAS 785, 670
    MOVE_ALIAS 793, 185
    MOVE_ALIAS 794, 416
    MOVE_ALIAS 795, 63
    MOVE_ALIAS 824, 556
    MOVE_ALIAS 825, 247
    MOVE_ALIAS 857, 453

    MOVE_ALIAS 784, 679
    MOVE_ALIAS 786, 304
    MOVE_ALIAS 787, 412
    MOVE_ALIAS 788, 680
    MOVE_ALIAS 789, 595
    MOVE_ALIAS 790, 60
    MOVE_ALIAS 806, 679
    MOVE_ALIAS 814, 530
    MOVE_ALIAS 815, 503
    MOVE_ALIAS 817, 480
    MOVE_ALIAS 821, 58
    MOVE_ALIAS 822, 399
    MOVE_ALIAS 823, 680
    MOVE_ALIAS 869, 185
    MOVE_ALIAS 877, 717
    MOVE_ALIAS 888, 458

    /* Displaced stock instruction. */
    mov     r0, r1
    b       MOVE_ANIMATION_CONTINUE
    .ltorg
.size donor_move_animation_alias, . - donor_move_animation_alias

.section .text.move_handler_alias, "ax", %progbits
.global donor_move_handler_alias
.type donor_move_handler_alias, %function
donor_move_handler_alias:
    /* Preserve the accepted Ruination -> Nature's Madness registration. */
    cmp     r1, r5
    beq     1f
    ldr     ip, =877
    cmp     r5, ip
    bne     1f
    ldr     ip, =717
    cmp     r1, ip
1:
    b       MOVE_HANDLER_LOOKUP_CONTINUE
    .ltorg
.size donor_move_handler_alias, . - donor_move_handler_alias
