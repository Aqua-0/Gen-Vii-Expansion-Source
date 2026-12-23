/* Ability 317 shares its message and effect triggers. Check the holder on
 * entry (109) or after an ability change (167) so another battler cannot
 * trigger the boost.
 */
.syntax unified
.arm
.global special_order_message, apply_special_order
special_order_message:
 sub ip,r7,#256
 cmp ip,#61
 bne resume_message_check
 cmp r6,#109
 cmpne r6,#167
 bne resume_message_check
 bl check_order_holder
 cmp r0,#0
 bne show_order_message
 b delegate_order_message
resume_message_check:
 cmp r7,#234
 b window_continue
apply_special_order:
 sub ip,r7,#256
 cmp ip,#61
 bne resume_ability_check
 cmp r6,#109
 cmpne r6,#167
 bne finish_order_event
 bl check_order_holder
 cmp r0,#0
 beq finish_order_event
 mov r0,r5
 mov r1,r8
 mov r2,r8
 mov r3,#3
 bl queue_order_boost
 b finish_order_event
resume_ability_check:
 cmp r7,#234
 b effect_continue
