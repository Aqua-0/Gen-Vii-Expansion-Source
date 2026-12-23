/* Read the attacker's effective ability before blocking the move. Mold
 * Breaker, Turboblaze and Teravolt bypass this check.
 */
check_good_as_gold_bypass:
    mov r1,r0
    mov r0,r5
    bl LOOK_UP_BATTLER
    mov r1,#17
    bl READ_BATTLER_FIELD
    cmp r0,#104
    cmpne r0,#163
    cmpne r0,#164
    beq PATCH_FINISH_ABILITY_EVENT
    mov r0,#18
    b BATTLE_TARGET_113C54
