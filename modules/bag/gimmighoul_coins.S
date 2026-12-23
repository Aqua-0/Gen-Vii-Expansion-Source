.syntax unified
.arm

/*
 * Custom use-item evolution behavior for the pinned Ultra Sun 1.0 Bag.cro.
 *
 * Gimmighoul Coin is deliberately cloned from the stock use-on-Pokemon
 * evolution-item path.  The evolution GARC therefore remains authoritative
 * for species/form matching, while this wrapper adds the one rule that the
 * stock condition cannot express: the Bag must contain at least 999 Coins.
 *
 * Item evolution arguments:
 *   r0 = pointer to Pokémon data
 *   r1 = pointer to evolution context
 *   r2 = item ID
 *   r3 = evolved MonsNo*
 *   [sp] = evolution-route index*
 */
.section .text
.global gimmighoul_can_evolve_by_item
.type gimmighoul_can_evolve_by_item, %function
gimmighoul_can_evolve_by_item:
    ldr     r12, =994
    cmp     r2, r12
    bne     9f

    /*
     * Preserve the incoming call and reproduce its fifth stack argument for
     * the retail item eligibility check implementation.
     */
    push    {r4-r8, lr}
    sub     sp, sp, #8
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    ldr     r8, [sp, #32]
    str     r8, [sp]
    bl      0x000002c0
    cmp     r0, #0
    beq     8f

    /*
     * manager -> game data -> save data -> inventory
     * Retail layout contracts:
     *   game data = +0x24
     *   save data     = +0x04
     *   inventory      = +0x08
     */
    bl      0x000002b0
    ldr     r0, [r0, #0x24]
    ldr     r0, [r0, #0x04]
    add     r0, r0, #0x08
    mov     r1, r6
    bl      0x00000968
    ldr     r1, =999
    cmp     r0, r1
    movlo   r0, #0
    movhs   r0, #1

8:
    add     sp, sp, #8
    pop     {r4-r8, pc}

9:
    b       0x000002c0
.size gimmighoul_can_evolve_by_item, . - gimmighoul_can_evolve_by_item

/*
 * The item consumption routine normally removes one evolution item.  Its call site
 * already supplies MyItem*, selected item ID, and quantity one in r0-r2.
 */
.global gimmighoul_consume_evolution_item
.type gimmighoul_consume_evolution_item, %function
gimmighoul_consume_evolution_item:
    ldr     r12, =994
    cmp     r1, r12
    ldreq   r2, =999
    b       0x00000970
.size gimmighoul_consume_evolution_item, . - gimmighoul_consume_evolution_item

.ltorg
