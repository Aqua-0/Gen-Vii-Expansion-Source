/*
 * Cumulative move batch 6 additions.
 *
 * The accepted batch-5 image remains frozen at its original addresses.
 * Batch 6 adds nine canonical move factors, three data-only moves, a guarded
 * consecutive-use selector, and the stock Strong Jaw bite classification for
 * Fishious Rend.
 */



.equ EVENT_WAZA_DMG_PROC2, 84
.equ EVENT_UNCATEGORIZE_WAZA_NO_TARGET, 192

.equ EVAR_RATIO, 57
.equ EVAR_TYPEAFF, 61

.equ BTL_POKEPARAM_ID_OFFSET, 0x19
.equ BTL_POKEPARAM_TURNFLAG_OFFSET, 0x250
.equ TURNFLG_ACTION_DONE_MASK, 0x02

.equ BTL_STRTYPE_SET, 2
.equ BTL_STRID_SET_WAZA_CANT_USE, 0x4c4

.macro BATCH6_DISPATCH_ID move_id, destination
    ldr     ip, =\move_id
    cmp     r7, ip
    beq     \destination
.endm

.section .text.damage_alias, "ax", %progbits
.global damage_move_animation_alias
.type damage_move_animation_alias, %function
damage_move_animation_alias:
    MOVE_ALIAS 754, 528
    MOVE_ALIAS 755, 242
    MOVE_ALIAS 830, 444
    MOVE_ALIAS 845, 400
    MOVE_ALIAS 849, 236
    MOVE_ALIAS 850, 347
    MOVE_ALIAS 878, 370
    MOVE_ALIAS 879, 528
    MOVE_ALIAS 887, 529
    MOVE_ALIAS 893, 484
    MOVE_ALIAS 901, 586
    MOVE_ALIAS 907, 406
    MOVE_ALIAS 910, 444
    MOVE_ALIAS 917, 304

    /* The accepted cumulative selector performs the displaced instruction. */
    b       terrain_move_animation_alias
    .ltorg
.size damage_move_animation_alias, . - damage_move_animation_alias

.section .text.damage_handler_alias, "ax", %progbits
.global damage_move_handler_alias
.type damage_move_handler_alias, %function
damage_move_handler_alias:
    /*
     * Dummy Soak factors provide a canonical sub-ID for guarded custom
     * callbacks.  Stone Axe and Ceaseless Edge instead borrow the exact
     * Stealth Rock and Spikes handlers, whose event is remapped only after a
     * successful damage sequence.
     */
    NEW_HANDLER_ALIAS 754, 487
    NEW_HANDLER_ALIAS 755, 487
    NEW_HANDLER_ALIAS 830, 446
    NEW_HANDLER_ALIAS 845, 191
    NEW_HANDLER_ALIAS 849, 487
    NEW_HANDLER_ALIAS 850, 487
    NEW_HANDLER_ALIAS 878, 487
    NEW_HANDLER_ALIAS 879, 487
    NEW_HANDLER_ALIAS 907, 487

    /* Data-only candidates need no special factor registration. */
    b       terrain_move_handler_alias
8:
    cmp     r1, ip
    b       MOVE_HANDLER_LOOKUP_CONTINUE
    .ltorg
.size damage_move_handler_alias, . - damage_move_handler_alias

.section .text.damage_event_entry, "ax", %progbits
.global damage_event_factor_entry
.type damage_event_factor_entry, %function
damage_event_factor_entry:
    /*
     * Return codes:
     *   0 = suppress this factor
     *   1 = scan its stock event table with the original event
     *   2 = scan it as UNCATEGORIZE_WAZA_NO_TARGET
     */
    push    {r0, r1, r2, r3, lr}
    sub     sp, sp, #4
    mov     r0, r7
    ldr     r1, [sp, #36]
    ldr     r2, [sp, #8]
    bl      damage_event_dispatch
    mov     ip, r0
    add     sp, sp, #4
    pop     {r0, r1, r2, r3, lr}

    cmp     ip, #0
    beq     EVENT_FACTOR_EXIT
    cmp     ip, #2
    moveq   r1, #EVENT_UNCATEGORIZE_WAZA_NO_TARGET

    ldr     r0, [r7, #0x18]
    ldr     r8, [r7, #0x08]
    b       EVENT_FACTOR_CONTINUE
.size damage_event_factor_entry, . - damage_event_factor_entry

.section .text.damage_dispatch, "ax", %progbits
.global damage_event_dispatch
.type damage_event_dispatch, %function
damage_event_dispatch:
    push    {r4, r5, r6, r7, r8, r9, r10, r11, lr}
    sub     sp, sp, #4
    mov     r4, r0                  /* factor */
    mov     r5, r1                  /* battle state */
    mov     r6, r2                  /* event */

    ldrb    r0, [r4, #0x10]
    cmp     r0, #0                  /* FACTOR_TYPE_WAZA */
    bne     damage_move_parent_dispatch
    ldrh    r7, [r4, #0x38]        /* canonical move sub-ID */
    ldrb    r8, [r4, #0x3a]        /* dependent attacker ID */

    BATCH6_DISPATCH_ID 754, damage_move_first_action_power
    BATCH6_DISPATCH_ID 755, damage_move_first_action_power
    BATCH6_DISPATCH_ID 830, damage_move_post_hit_hazard
    BATCH6_DISPATCH_ID 845, damage_move_post_hit_hazard
    BATCH6_DISPATCH_ID 849, damage_move_cure_status
    BATCH6_DISPATCH_ID 850, damage_move_cure_status
    BATCH6_DISPATCH_ID 878, damage_move_super_effective_power
    BATCH6_DISPATCH_ID 879, damage_move_super_effective_power
    BATCH6_DISPATCH_ID 907, damage_move_fickle_beam
    b       damage_move_parent_dispatch
