/* Unsigned subtraction tests IDs 729 through 741, 743 and 757 through 774.
 * Resume the retail comparison for all others.
 */
turn_metronome_implemented:
    ldr ip,=729
    sub r3,r2,ip
    cmp r3,#12
    bls BATTLE_TARGET_0B087C
    ldr ip,=743
    sub r3,r2,ip
    cmp r3,#0
    bls BATTLE_TARGET_0B087C
    ldr ip,=757
    sub r3,r2,ip
    cmp r3,#17
    bls BATTLE_TARGET_0B087C
    cmp r1,#0
    b BATTLE_TARGET_0B0810

.ltorg
