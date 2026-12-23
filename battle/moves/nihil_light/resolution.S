/* This link unit also serves Court Change. The local aliases refer to helpers
 * in separately linked battle sections.
 */
.syntax unified
.arm
.equ FINAL_EVAR_DEF, 4
.equ FINAL_SIDE_EFFECT_COUNT, 19
.equ FINAL_HANDEX_SIDE_REMOVE, 29
.equ FINAL_EVAR_TYPE_AFFINITY, 61
.equ FINAL_EVENT_DEF_GUARD, 75
.equ FINAL_EVENT_REWRITE_AFFINITY, 80
.equ FINAL_SIDE_MANAGER_PTR, 816
.equ finish_move_event, PATCH_FINISH_MOVE_EVENT
.equ effect_nihil_guard, PATCH_EFFECT_NIHIL_GUARD
.equ attacker_is_move_user, PATCH_ATTACKER_IS_MOVE_USER
.equ effect_push_side_remove_one, PATCH_EFFECT_PUSH_SIDE_REMOVE_ONE
.equ effect_push_side_add, PATCH_EFFECT_PUSH_SIDE_ADD
.section .text.nihil_court,"ax"
nihil_resolution:
    cmp     r6, #FINAL_EVENT_DEF_GUARD
    beq     effect_nihil_guard
    cmp     r6, #FINAL_EVENT_REWRITE_AFFINITY
    bne     finish_move_event
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, #FINAL_EVAR_TYPE_AFFINITY
    bl      READ_EVENT_FIELD
    cmp     r0, #0
    bne     finish_move_event
    mov     r0, #FINAL_EVAR_DEF
    bl      READ_EVENT_FIELD
    mov     r1, r0
    mov     r0, r5
    bl      LOOK_UP_BATTLER
    bl      READ_BATTLER_TYPE
    and     r1, r0, #0x1f
    mov     r2, r0, lsr #5
    and     r2, r2, #0x1f
    cmp     r1, #17
    cmpne   r2, #17
    bne     finish_move_event
    mov     r0, #FINAL_EVAR_TYPE_AFFINITY
    mov     r1, #7
    bl      WRITE_EVENT_FIELD
    b       finish_move_event

.ltorg
