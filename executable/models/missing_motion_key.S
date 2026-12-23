.syntax unified
.arm

/*
 * Null guard for motion key timing lookup.
 *
 * Converted post-Gen-VII GFBMOT resources can legitimately omit the optional
 * key-animation node used for named timings such as "AK_EffectStart01".
 * GetKeyTiming The retail timing lookup GetKeyTiming assumes that node is always present and dereferences it.
 *
 * The hook replaces the stock load of the animation node inheritance
 * pointer.  If the selected motion has no resource wrapper, or its embedded
 * resource node subobject has no virtual table, it jumps to the function's
 * existing `return -1` epilogue.  Otherwise it retains the checked pointer
 * and returns to the stock function.
 *
 * The Battle caller already treats -1 as "no authored attack key" and uses
 * its stock 20-frame fallback.
 */

.section .text

.global poke_model_key_timing_resource_guard
.type poke_model_key_timing_resource_guard, %function
poke_model_key_timing_resource_guard:
    cmp     r7, #0
    beq     MOTION_FAILURE_ADDRESS
    ldr     r0, [r7, #8]
    cmp     r0, #0
    beq     MOTION_FAILURE_ADDRESS
    bx      lr
.size poke_model_key_timing_resource_guard, . - poke_model_key_timing_resource_guard

.ltorg
