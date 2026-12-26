.syntax unified
.arm

/*
 * Item-icon lookup extension for the selected executable.
 *
 * The stock ItemIcon methods inline a direct
 * item icon index table[item_id] load.  Their two lookup instructions call this
 * helper instead.
 *
 * Entry:
 *   r2 = item ID
 *
 * Exit:
 *   r1 = item-icon GARC member
 *
 * r0, r2, r3, and r12 are preserved because the first inlined caller keeps
 * live values in r0 and r12 across the lookup.
 */
.section .text
.global item_icon_lookup_r2_to_r1
.type item_icon_lookup_r2_to_r1, %function
item_icon_lookup_r2_to_r1:
    /* Appended item IDs 960..1023 map to icon members 769..832. */
    cmp     r2, #960
    blo     check_reused_ids
    cmp     r2, #1024
    sublo   r1, r2, #191
    bxlo    lr

    /* Defensive fallback for values outside the ten-bit item namespace. */
    mov     r1, #768
    bx      lr

check_reused_ids:
    /* Data Cards 505..531 skip the Prism slot at 521. */
    add     r1, r2, #7
    sub     r1, r1, #512
    cmp     r1, #26
    bhi     check_unused_ids
    cmp     r1, #16
    beq     stock_lookup
    subhi   r1, r1, #1
    b       reclaimed_icon

check_unused_ids:
    sub     r1, r2, #880
    sub     r1, r1, #5
    cmp     r1, #7
    bhi     stock_lookup
    add     r1, r1, #26
reclaimed_icon:
    add     r1, r1, #832
    add     r1, r1, #1
    bx      lr

stock_lookup:
    ldr     r1, stock_item_icon_table
    ldr     r1, [r1, r2, lsl #2]
    bx      lr

.balign 4
stock_item_icon_table:
    .word   ITEM_ICONS_ADDRESS
.size item_icon_lookup_r2_to_r1, . - item_icon_lookup_r2_to_r1

/*
 * The synchronous lookup has the item and destination in r5.  Adapt it to
 * the common r2-to-r1 helper while retaining r2 and the caller's link.
 */
.balign 4
.global item_icon_lookup_r5_to_r5
.type item_icon_lookup_r5_to_r5, %function
item_icon_lookup_r5_to_r5:
    push    {r2, lr}
    mov     r2, r5
    bl      item_icon_lookup_r2_to_r1
    mov     r5, r1
    pop     {r2, pc}
.size item_icon_lookup_r5_to_r5, . - item_icon_lookup_r5_to_r5
