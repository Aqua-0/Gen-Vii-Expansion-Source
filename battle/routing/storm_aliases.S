/*
 * Cumulative move batch 3 additions.
 *
 * The included Ability-batch-4 image remains byte-for-byte available at its
 * accepted addresses.  This batch installs a larger animation selector,
 * extends move-handler registration, keeps the Forces of Nature storms from
 * inheriting Thunder/Hurricane's unrelated Fly and harsh-sun rules, and adds
 * Pyro Ball to Bulletproof's stock projectile classification.
 */

.section .text.storm_alias, "ax", %progbits
.global storm_move_animation_alias
.type storm_move_animation_alias, %function
storm_move_animation_alias:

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

    /* Candidate move batch 3. */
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

    /* Displaced stock instruction. */
    mov     r0, r1
    b       MOVE_ANIMATION_CONTINUE
    .ltorg
.size storm_move_animation_alias, . - storm_move_animation_alias

.section .text.storm_handler_alias, "ax", %progbits
.global storm_move_handler_alias
.type storm_move_handler_alias, %function
storm_move_handler_alias:
    /* Preserve normal stock registrations. */
    cmp     r1, r5
    beq     9f

    /* Ruination (877) -> Nature's Madness (717). */
    ldr     ip, =877
    cmp     r5, ip
    ldreq   ip, =717
    beq     8f

    /* Make It Rain (874) -> Pay Day (6) for post-battle payout. */
    ldr     ip, =874
    cmp     r5, ip
    moveq   ip, #6
    beq     8f

    /*
     * Bleakwind/Wildbolt/Sandsear Storm (846-848) -> Thunder (87).
     * The rain-accuracy event is shared.  Separate identity guards below
     * suppress Thunder/Hurricane's Fly targeting and harsh-sun penalty.
     */
    ldr     ip, =846
    sub     ip, r5, ip
    cmp     ip, #2
    movls   ip, #87
    bhi     9f

8:
    cmp     r1, ip
9:
    b       MOVE_HANDLER_LOOKUP_CONTINUE
    .ltorg
.size storm_move_handler_alias, . - storm_move_handler_alias
