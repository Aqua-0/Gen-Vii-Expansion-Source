/*
 * Complete cumulative Battle image plus Mega Zygarde's reversible
 * Core Enforcer -> Nihil Light battle alias.
 *
 * The saved move remains Core Enforcer (687).  Only the displayed move ID
 * is changed while the live battler is Zygarde form 5, so the stock linked
 * truth/surface PP path continues to persist PP against move 687 and naturally
 * restores it after battle.
 */

    .syntax unified
    .arch armv6k
    .arm


    .equ MONSNO_ZYGARDE,               718
    .equ FORMNO_ZYGARDE_MEGA,            5
    .equ WAZANO_CORE_ENFORCER,         687
    .equ WAZANO_NIHIL_LIGHT,           920

    .equ BPP_MONSNO_OFFSET,           0x0c
    .equ BPP_WAZA_OFFSET,            0x1fc
    .equ BPP_FORMNO_OFFSET,          0x239
    .equ WAZA_SET_SIZE,               0x0e
    .equ WAZA_TRUTH_NUMBER_OFFSET,     0x00
    .equ WAZA_SURFACE_NUMBER_OFFSET,   0x06
    .equ PTL_WAZA_MAX,                    4

    .section .text.zygarde_nihil, "ax", %progbits
    .balign 4

/*
 * Apply the presentation/execution ID to every Core Enforcer slot.
 *
 * r0 = BTL_POKEPARAM*
 *
 * This leaf routine intentionally changes only surface.number.  PP, PP Max,
 * PP Ups, use flags, fLinked, and truth.number remain under the stock engine's
 * ownership.
 */
    .global zygarde_nihil_apply_surface
    .type zygarde_nihil_apply_surface, %function
zygarde_nihil_apply_surface:
    ldr     r1, =WAZANO_CORE_ENFORCER
    mov     r2, r1
    ldrh    r3, [r0, #BPP_MONSNO_OFFSET]
    ldr     ip, =MONSNO_ZYGARDE
    cmp     r3, ip
    bne     1f
    ldrb    r3, [r0, #BPP_FORMNO_OFFSET]
    cmp     r3, #FORMNO_ZYGARDE_MEGA
    moveq   r2, #WAZANO_NIHIL_LIGHT
1:
    add     r0, r0, #BPP_WAZA_OFFSET
    mov     r3, #PTL_WAZA_MAX
2:
    ldrh    ip, [r0, #WAZA_TRUTH_NUMBER_OFFSET]
    cmp     ip, r1
    bne     3f
    cmp     r2, r1
    bne     4f
    ldrh    ip, [r0, #WAZA_SURFACE_NUMBER_OFFSET]
    cmp     ip, #WAZANO_NIHIL_LIGHT
    bne     3f
4:
    strh    r2, [r0, #WAZA_SURFACE_NUMBER_OFFSET]
3:
    add     r0, r0, #WAZA_SET_SIZE
    subs    r3, r3, #1
    bne     2b
    bx      lr
    .size zygarde_nihil_apply_surface, .-zygarde_nihil_apply_surface

/*
 * Replaces the return at 0x7ddf0 in battler initialization.
 * r4 still contains the refreshed BTL_POKEPARAM and the stock callee-save
 * frame is still on the stack.
 */
    .global zygarde_nihil_setup_return
    .type zygarde_nihil_setup_return, %function
zygarde_nihil_setup_return:
    mov     r0, r4
    bl      zygarde_nihil_apply_surface
    pop     {r4, r5, r6, pc}
    .size zygarde_nihil_setup_return, .-zygarde_nihil_setup_return

/*
 * Replaces "mov r0, r9" at 0x14814 in the fight handler, immediately
 * before the engine reads action->fight.waza.  Mega Evolution is a preceding
 * action in the same turn, so an action chosen as Core Enforcer must be
 * rewritten after the form change but before orgWaza is captured.
 *
 * Retail register contract at this site:
 *   r6 = attacker BTL_POKEPARAM*
 *   r9 = BTL_ACTION_PARAM*
 */
    .global zygarde_nihil_fight_action
    .type zygarde_nihil_fight_action, %function
zygarde_nihil_fight_action:
    push    {r4, lr}
    ldrh    r0, [r6, #BPP_MONSNO_OFFSET]
    ldr     r1, =MONSNO_ZYGARDE
    cmp     r0, r1
    bne     5f
    ldrb    r0, [r6, #BPP_FORMNO_OFFSET]
    cmp     r0, #FORMNO_ZYGARDE_MEGA
    bne     5f

    mov     r0, r6
    bl      zygarde_nihil_apply_surface

    ldr     r0, [r9]
    mov     r1, r0, lsr #8
    uxth    r1, r1
    ldr     r2, =WAZANO_CORE_ENFORCER
    cmp     r1, r2
    bne     5f
    ldr     r1, =0xff0000ff
    and     r0, r0, r1
    mov     r1, #WAZANO_NIHIL_LIGHT
    orr     r0, r0, r1, lsl #8
    str     r0, [r9]
5:
    pop     {r4, lr}
    mov     r0, r9
    b       ZYGARDE_NIHIL_FIGHT_CONTINUE
    .ltorg
    .size zygarde_nihil_fight_action, .-zygarde_nihil_fight_action
