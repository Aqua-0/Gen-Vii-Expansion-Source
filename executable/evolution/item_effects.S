.syntax unified
.arm

/*
 * Post-evolution item handlers for the selected executable.
 *
 * The evolution routine has already changed the species when this detour runs.
 * Its preserved registers are:
 *   r4 = pointer to Pokémon data
 *   r5 = evolution route index
 *   r6 = evolution condition
 *   r7 = evolved species
 *
 * Milcery's seven use-item routes occupy slots 0..6.  Their route index is
 * therefore also the local Alcremie Sweet-decoration value stored in PK7
 * FormArgument (the engine's multi-purpose work word).
 */
.section .text
.global item_post_evolution_handler
.type item_post_evolution_handler, %function
item_post_evolution_handler:
    ldr     r12, =869
    cmp     r7, r12
    bne     clear_progress
    cmp     r5, #6
    bhi     1f

    /* Keep the call site eight-byte aligned and preserve its scratch slot. */
    push    {r3, lr}
    mov     r0, r4
    mov     r1, r5
    bl      SET_EVOLUTION_FORM_DATA
    pop     {r3, lr}

1:
    /* Reproduce the displaced instruction and return to Evolve+0xa4. */
    cmp     r6, #6
    bx      lr
.size item_post_evolution_handler, . - item_post_evolution_handler

