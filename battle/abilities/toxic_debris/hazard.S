/* Select opposing side from the holder, including ally hits. */
choose_toxic_debris_side:
    mov r0,r8
    bl FIND_BATTLER_TRAINER
    and r2,r0,#1
    eor r2,r2,#1
    b BATTLE_TARGET_116628
.ltorg
