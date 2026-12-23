.syntax unified
.arm
.section .text.retreat_guard,"ax"
/* The persistent factor receives other uncategorized moves (including Protect).
 * Only No Retreat may run its boosts/trap. Keep the existing execution check
 * and localized handler intact. */
no_retreat_protect_guard:
    cmp r6,#191
    bne 1f
    push {r0,r1,r2,r3,ip,lr}
    mov r0,#18
    bl READ_EVENT_FIELD
    ldr ip,=748
    cmp r0,ip
    pop {r0,r1,r2,r3,ip,lr}
    bne PATCH_FINISH_MOVE_EVENT
1:
    cmp r6,#37
    b BATTLE_TARGET_116DEC
.ltorg
