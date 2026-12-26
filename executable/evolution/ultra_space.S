.syntax unified
.arm

.section .ultra_space, "ax"
    b       ultra_space_level

.text
/* Method 41 already passed the level check. A nonzero argument also
 * requires the move, so Mime Jr. still needs Mimic in Ultra Space. */
ultra_space_level:
    ldrsb   r0, [r5, #4]
    cmp     r0, #0
    ldrhne  r1, [r4, #2]
    cmpne   r1, #0
    bne     check_known_move
    pop     {r4-r8, pc}
