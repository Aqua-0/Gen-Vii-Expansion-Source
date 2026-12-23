/* Jump to the extended implementation. The padding preserves the locations of
 * later handlers in the same section.
 */
expanded_ability_good_as_gold:
    b       expanded_ability_good_as_gold_full
    .rept   17
    nop
    .endr
