/*
 * Cumulative move batch 4 additions.
 *
 * The included move-batch-3 image remains byte-for-byte available at its
 * accepted addresses. This batch installs the cumulative 80-move
 * presentation selector, adds nine stock-family move registrations, varies
 * Crush Grip's 120-power ceiling to Hard Press's 100, and classifies both new
 * crash moves for Reckless.
 */


.macro HANDLER_ALIAS move_id, donor_id
    ldr     ip, =\move_id
    cmp     r5, ip
    ldreq   ip, =\donor_id
    beq     8f
.endm

.section .text.power_alias, "ax", %progbits
.global power_move_animation_alias
.type power_move_animation_alias, %function
power_move_animation_alias:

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

    MOVE_ALIAS 777, 270
    MOVE_ALIAS 778, 523
    MOVE_ALIAS 780, 299
    MOVE_ALIAS 811, 270
    MOVE_ALIAS 818, 594
    MOVE_ALIAS 819, 435
    MOVE_ALIAS 832, 94
    MOVE_ALIAS 834, 127
    MOVE_ALIAS 836, 556
    MOVE_ALIAS 837, 349
    MOVE_ALIAS 838, 370
    MOVE_ALIAS 840, 403
    MOVE_ALIAS 842, 334
    MOVE_ALIAS 843, 167
    MOVE_ALIAS 846, 196
    MOVE_ALIAS 847, 435
    MOVE_ALIAS 848, 257
    MOVE_ALIAS 855, 465
    MOVE_ALIAS 858, 321
    MOVE_ALIAS 859, 360
    MOVE_ALIAS 865, 594
    MOVE_ALIAS 870, 348
    MOVE_ALIAS 871, 552
    MOVE_ALIAS 872, 453
    MOVE_ALIAS 874, 6

    /* Candidate batch 4. */
    MOVE_ALIAS 779, 463
    MOVE_ALIAS 781, 713
    MOVE_ALIAS 782, 484
    MOVE_ALIAS 791, 505
    MOVE_ALIAS 812, 369
    MOVE_ALIAS 820, 434
    MOVE_ALIAS 828, 428
    MOVE_ALIAS 831, 605
    MOVE_ALIAS 833, 200
    MOVE_ALIAS 839, 398
    MOVE_ALIAS 841, 247
    MOVE_ALIAS 844, 506
    MOVE_ALIAS 853, 136
    MOVE_ALIAS 884, 490
    MOVE_ALIAS 885, 488
    MOVE_ALIAS 886, 352
    MOVE_ALIAS 890, 430
    MOVE_ALIAS 891, 533
    MOVE_ALIAS 895, 427
    MOVE_ALIAS 896, 172
    MOVE_ALIAS 897, 399
    MOVE_ALIAS 898, 441
    MOVE_ALIAS 899, 370
    MOVE_ALIAS 900, 583
    MOVE_ALIAS 902, 202
    MOVE_ALIAS 909, 389
    MOVE_ALIAS 911, 544
    MOVE_ALIAS 912, 462
    MOVE_ALIAS 916, 528
    MOVE_ALIAS 919, 188

    /* Displaced stock instruction. */
    mov     r0, r1
    b       MOVE_ANIMATION_CONTINUE
    .ltorg
.size power_move_animation_alias, . - power_move_animation_alias

.section .text.power_handler_alias, "ax", %progbits
.global power_move_handler_alias
.type power_move_handler_alias, %function
power_move_handler_alias:
    /* Preserve ordinary stock registrations. */
    cmp     r1, r5
    beq     9f

    /* Accepted special registrations. */
    HANDLER_ALIAS 877, 717
    HANDLER_ALIAS 874, 6
    /*
     * A trapping record applies residual damage on its own, but the stock
     * handler is still required to persist the canonical move ID in the
     * volatile status. Without it, the end-of-turn message resolves ID 0
     * ("--") instead of the trapping move's name.
     */
    HANDLER_ALIAS 819, 463

    /* Bleakwind/Wildbolt/Sandsear Storm -> Thunder's rain event. */
    ldr     ip, =846
    sub     ip, r5, ip
    cmp     ip, #2
    movls   ip, #87
    bls     8f

    /* Candidate stock-family registrations. */
    HANDLER_ALIAS 779, 463
    HANDLER_ALIAS 812, 369
    HANDLER_ALIAS 820, 323
    HANDLER_ALIAS 833, 200
    HANDLER_ALIAS 839, 474
    HANDLER_ALIAS 844, 506
    HANDLER_ALIAS 853, 136
    HANDLER_ALIAS 909, 389
    HANDLER_ALIAS 912, 462
    HANDLER_ALIAS 916, 136

    /* No alias: restore the displaced stock comparison flags. */
    cmp     r1, r5
    b       9f
8:
    cmp     r1, ip
9:
    b       MOVE_HANDLER_LOOKUP_CONTINUE
    .ltorg
.size power_move_handler_alias, . - power_move_handler_alias
