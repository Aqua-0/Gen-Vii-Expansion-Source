.syntax unified
.arm

/* Successor to the frozen battle_effect_moves.json build (SHA-256 204a518a...).
 * Keep the cumulative source and its downstream hash contracts frozen.
 * These sections replace exactly one instruction each at the linked offsets.
 */
.section .text.population_accuracy, "ax", %progbits
/* effect_population_bomb, after HITCOUNT=10:
 * Allow the registered Triple Kick HIT_COUNT handler to set AVOID_FLAG=true.
 * Its escalating POWER_BASE handler remains suppressed by the original code.
 */
b PATCH_ALLOW_MOVE_EVENT /* allow_move_event */

.section .text.salt_target, "ax", %progbits
/* effect_salt_cure, event DAMAGEPROC_END_HIT_REAL (158):
 * The damage completion event publishes TARGET1 (6), not DEF (4).
 * Pass that resolved target to the existing persistent-state allocator.
 */
mov r0, #6
