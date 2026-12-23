/* The stored target determines which Fire attacks get a multiplier. The
 * original user need not be the later attacker.
 */
.syntax unified
.arch armv6k
.arm
.equ EVAR_POKEID_ATK, 3
.equ FINAL_EVAR_DEF, 4
.equ REM_FACTOR_ABILITY, 4
.equ EVAR_TARGET_POKECNT, 5
.equ FINAL_BPP_SPEED_RANK, 5
.equ EVAR_POKEID_TARGET1, 6
.equ FINAL_EVAR_TARGET1, 6
.equ FINAL_TYPE_FIRE, 9
.equ FINAL_HANDEX_ADD_SICK, 11
.equ HANDEX_CHANGE_TYPE, 21
.equ FINAL_SICK_TRAP, 22
.equ FINAL_EVAR_WAZA_TYPE, 25
.equ EVAR_WAZA_POWER_RATIO, 53
.equ EVENT_WAZA_POWER, 71
.equ FINAL_EVENT_WAZA_POWER, 71
.equ FINAL_EVENT_DAMAGE_END_HIT, 158
.equ EVENT_UNCATEGORIZE_WAZA, 191
.equ FINAL_EVENT_UNCATEGORIZE, 191
.equ finish_field_move_event, PATCH_FINISH_FIELD_MOVE_EVENT
.equ finish_damage_move_event, PATCH_FINISH_DAMAGE_MOVE_EVENT
.equ double_move_power, PATCH_DOUBLE_MOVE_POWER
.equ finish_move_event, PATCH_FINISH_MOVE_EVENT
.equ effect_tar_validate, PATCH_EFFECT_TAR_VALIDATE
.equ attacker_is_move_user, PATCH_ATTACKER_IS_MOVE_USER
.equ queue_stat_change_with_stack_amount, PATCH_QUEUE_STAT_CHANGE_WITH_STACK_AMOUNT
.equ effect_push_trap, PATCH_EFFECT_PUSH_TRAP
.equ runtime_post_hit_suppress, PATCH_RUNTIME_POST_HIT_SUPPRESS
.equ runtime_post_hit_parent, PATCH_RUNTIME_POST_HIT_PARENT
.equ unified_init_message, PATCH_UNIFIED_INIT_MESSAGE
.equ unified_queue_message, PATCH_UNIFIED_QUEUE_MESSAGE
.equ unified_effect_push_remove_item, PATCH_UNIFIED_EFFECT_PUSH_REMOVE_ITEM
.equ MSG_TAR,1986
.equ MSG_JAW,65915
.equ MSG_FICKLE,2066

.section .text.sept,"ax"
turn_effect_tar_shot:
    cmp     r6, #FINAL_EVENT_UNCATEGORIZE
    beq     1f
    cmp     r6, #FINAL_EVENT_WAZA_POWER
    bne     effect_tar_validate
    ldr     r9, [r4, #0x20]
    cmp     r9, #0
    beq     finish_move_event
    mov     r0, #FINAL_EVAR_DEF
    bl      READ_EVENT_FIELD
    ldr     r1, [r4, #0x1c]
    cmp     r0, r1
    bne     finish_move_event
    mov     r0, #FINAL_EVAR_WAZA_TYPE
    bl      READ_EVENT_FIELD
    cmp     r0, #FINAL_TYPE_FIRE
    bne     finish_move_event
    mov     r0, #EVAR_WAZA_POWER_RATIO
    mov     r1, #0x2000
    bl      SCALE_EVENT_FIELD
    b       finish_move_event
1:
    mov r0,#18
    bl READ_EVENT_FIELD
    cmp r0,r7
    bne finish_move_event
    bl      attacker_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, #FINAL_EVAR_TARGET1
    bl      READ_EVENT_FIELD
    mov     r9, r0
    str     r0, [r4, #0x1c]
    mov     r0, #1
    str     r0, [r4, #0x20]
    str     r0, [r4, #0x34]
    mov     r0, r5
    mov     r1, r8
    mov     r2, r9
    mov     r3, #FINAL_BPP_SPEED_RANK
    mvn     r10, #0
    str     r10, [sp]
    bl      queue_stat_change_with_stack_amount
    mov r0,r5
    ldr r1,=MSG_TAR
    mov r2,r9
    mov r3,#0
    mov ip,#0
    bl unified_queue_message
    b       finish_move_event

.ltorg
