/* The native Trick check at 603a0 reads the target species and held
   item and returns NONZERO for protected pairs. Skip only this target. */
gas_item:
    push {r4,lr}
    mov r4,r2
    mov r1,r4
    bl BATTLE_TARGET_0603A0
    cmp r0,#0
    popne {r4,pc}
    mov r0,r5
    mov r1,r8
    mov r2,r4
    pop {r4,lr}
    b PATCH_EFFECT_PUSH_REMOVE_ITEM
