/* Include Misty Explosion (802) in the Explosion (153) check. The next retail
 * instruction consumes the comparison flags.
 */
check_damp_explosion_move:
    ldr ip,=802
    cmp r4,ip
    cmpne r4,#153
    b BATTLE_TARGET_0D5DD8
