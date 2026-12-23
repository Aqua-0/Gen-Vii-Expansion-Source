/* Check the effective ability at activation time. A suppressed or replaced
 * Wind Rider must skip the switch-in effect.
 */
check_wind_rider_holder:
    mov r0,r5
    mov r1,r8
    bl LOOK_UP_BATTLER
    mov r1,#17
    bl READ_BATTLER_FIELD
    ldr ip,=274
    cmp r0,ip
    bne PATCH_FINISH_ABILITY_EVENT
    b PATCH_SWITCH_IN_WIND_RIDER
.ltorg
