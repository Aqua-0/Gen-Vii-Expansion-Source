    .syntax unified
    .arm
    .text
    .global form_icon_lookup_patch

/*
 * Replace the form icon lookup in place. The profile supplies the retail
 * table addresses. The 0x1fe-byte flip table block now contains
 *
 *   +0x000  0x92-byte flip-delta bitset
 *   +0x092  added-form keys in icon-member order, then a zero sentinel
 *   +0x1a4  zero padding through the end of the old flip table block
 *
 * A set bit for normal icon member N means the retail flipped member was
 * N+1; a clear bit means it was N.  This exactly represents every retail
 * flip table entry while leaving all icon table records, including
 * their live flipTableSize fields, unchanged.
 *
 * Added base icons remain formulaic:
 *   species 808..1025 -> member 1154 + (species - 808)
 *
 * Added form keys use:
 *   key = species | (form << 11)
 *
 * Their members are implicit from list position:
 *   member = 1372 + list_index
 *
 * Unmatched stock keys use the retail form/gender table and the compact flip
 * bitset.  Egg and Bad Egg are the relocated species 1026 and 1027.
 *
 * The function is exactly 0xd4 bytes including its two literals, so the next
 * retail function stays in place.
 */
form_icon_lookup_patch:
    push    {r4, r5, r6, r7, r8, lr}
    mov     r4, r1
    mov     r5, r2
    ldr     r6, [sp, #24]
    mov     r8, #1152
    add     r8, r8, #1

    /*
     * Treat 1026/1027 or an asserted egg flag as the shared Egg icon.
     * The conditional compare retains the species-range result only for the
     * two relocated special IDs.
     */
    sub     ip, r0, #1024
    sub     ip, ip, #2
    cmp     ip, #2
    cmphs   r3, #0
    movne   r0, r8
    bne     done

    /* Linear scan is 136 keys at present: well below one frame's budget. */
    orr     r3, r0, r4, lsl #11
    ldr     r1, form_key_table
    add     r7, r8, #219
scan_forms:
    ldrh    r2, [r1], #2
    cmp     r2, #0
    beq     base_or_stock
    cmp     r2, r3
    moveq   r0, r7
    beq     done
    add     r7, r7, #1
    b       scan_forms

base_or_stock:
    cmp     r0, #808
    blo     stock
    sub     r2, r0, #808
    cmp     r2, #217
    addls   r0, r8, r2
    addls   r0, r0, #1
    movhi   r0, #0
    b       done

stock:
    /*
     * r1 is just past the compact form-key sentinel.  The fixed +0x5c gap
     * reaches the unchanged icon table.
     */
    add     r1, r1, #0x5c
    add     r0, r1, r0, lsl #4
    ldrh    r2, [r0, #12]
    cmp     r4, r2
    ldrlo   r0, [r0, #4]
    addlo   r0, r0, r4, lsl #1
    ldrhlo  r0, [r0]
    blo     have_normal
    cmp     r5, #1
    ldrheq  r0, [r0, #2]
    ldrhne  r0, [r0]

have_normal:
    cmp     r6, #0
    beq     done
    sub     r1, r1, #0x200
    ldrb    r1, [r1, r0, lsr #3]
    and     r2, r0, #7
    mov     r3, #1
    tst     r1, r3, lsl r2
    addne   r0, r0, #1

done:
    pop     {r4, r5, r6, r7, r8, pc}

form_key_table:
    .word   FORM_KEYS_ADDRESS

    /* Retain the original table pointer at the end of the function. */
stock_table:
    .word   ICON_RECORDS_ADDRESS
