.syntax unified
.arm

/*
 * Reins of Unity support for the pinned Ultra Sun 1.0 Bag.cro.
 *
 * The implementation deliberately reuses the retail fusion presentation,
 * party removal/restoration, and serialization fusion save data serialization.  Slot 1 is
 * shared with Dusk Mane Necrozma, so the retail empty-slot check makes the
 * two fusions mutually exclusive instead of growing the save format.
 */

.equ ITEM_REINS_OF_UNITY, 965
.equ MONS_CALYREX,         898
.equ MONS_GLASTRIER,       896
.equ MONS_SPECTRIER,       897
.equ UNION_SLOT_CALYREX,   1

.section .text

/*
 * Check item eligibility (bag, item, Pokémon).
 */
.global calyrex_check_item_use_form_change
.type calyrex_check_item_use_form_change, %function
calyrex_check_item_use_form_change:
    ldr     r12, =ITEM_REINS_OF_UNITY
    cmp     r1, r12
    bne     .Lcheck_stock

    push    {r4, lr}
    mov     r4, r2
    mov     r0, r2
    mov     r1, #2
    bl      0x00000700                  @ check for egg
    cmp     r0, #0
    bne     .Lcheck_false

    mov     r0, r4
    bl      0x00000268                  @ read species
    ldr     r1, =MONS_CALYREX
    cmp     r0, r1
    bne     .Lcheck_false

    mov     r0, r4
    bl      0x00000270                  @ read form
    cmp     r0, #2
    movls   r0, #1
    movhi   r0, #0
    pop     {r4, pc}

.Lcheck_false:
    mov     r0, #0
    pop     {r4, pc}

.Lcheck_stock:
    push    {r4, r5, r6, r7, r8, lr}
    b       0x0000f154
.size calyrex_check_item_use_form_change, . - calyrex_check_item_use_form_change

/*
 * Apply item (bag, item, Pokémon, position, catch flag).
 */
.global calyrex_item_use_form_change
.type calyrex_item_use_form_change, %function
calyrex_item_use_form_change:
    ldr     r12, =ITEM_REINS_OF_UNITY
    cmp     r1, r12
    bne     .Litem_use_stock

    push    {r4, r5, r6, r7, r8, lr}
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3
    ldr     r8, [sp, #24]               @ original fifth argument

    mov     r0, r6
    bl      0x00000270                  @ read form
    cmp     r0, #0
    bne     .Litem_use_separate

    sub     sp, sp, #16
    str     r8, [sp]
    ldr     r0, =MONS_CALYREX
    str     r0, [sp, #4]
    mov     r0, #0
    str     r0, [sp, #8]
    mov     r0, r4
    mov     r1, r5
    mov     r2, r6
    mov     r3, r7
    bl      0x000121e0                  @ fusion setup
    add     sp, sp, #16
    pop     {r4, r5, r6, r7, r8, pc}

.Litem_use_separate:
    cmp     r0, #1
    cmpne   r0, #2
    bne     .Litem_use_done
    mov     r0, r4
    mov     r1, r5
    mov     r2, r7
    bl      0x000122e8                  @ separation setup

.Litem_use_done:
    pop     {r4, r5, r6, r7, r8, pc}

.Litem_use_stock:
    push    {r4, r5, r6, r7, r8, r9, r10, lr}
    b       0x0000dde8
.size calyrex_item_use_form_change, . - calyrex_item_use_form_change

/*
 * Select fusion partner (bag, party position, item).
 */
.global calyrex_poke_item_union
.type calyrex_poke_item_union, %function
calyrex_poke_item_union:
    ldr     r12, [r2]
    mov     r12, r12, lsl #22
    mov     r12, r12, lsr #22
    ldr     r3, =ITEM_REINS_OF_UNITY
    cmp     r12, r3
    bne     .Lpoke_union_stock

    push    {r4, r5, r6, r7, r8, lr}
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2

    ldr     r0, [r4, #0x28]
    and     r1, r5, #0xff
    ldr     r0, [r0, #4]
    bl      0x000005e0                  @ get party member
    movs    r7, r0
    beq     .Lpoke_union_invalid

    /*
     * Retail mode change message is inline at this call site.  Keep the same
     * three calls before any helper that may install an error message.
     */
    ldr     r0, [r4, #0x7c]
    mov     r1, #0
    bl      0x0000a944
    ldr     r0, [r4, #0x70]
    mov     r1, #0
    bl      0x0000a92c
    ldr     r0, [r4, #0x70]
    mov     r1, #0
    bl      0x0000a860

    mov     r0, r7
    mov     r1, #2
    bl      0x00000700                  @ check for egg
    cmp     r0, #0
    bne     .Lpoke_union_invalid

    mov     r0, r7
    bl      0x00000268                  @ read species
    ldr     r8, =MONS_GLASTRIER
    cmp     r0, r8
    beq     .Lpoke_union_species_ok
    add     r8, r8, #1                  @ Spectrier
    cmp     r0, r8
    bne     .Lpoke_union_invalid

.Lpoke_union_species_ok:
    mov     r0, r7
    bl      0x00000280                  @ read HP
    cmp     r0, #0
    beq     .Lpoke_union_invalid

    mov     r0, r4
    mov     r1, #UNION_SLOT_CALYREX
    mov     r2, r5
    bl      0x00010e58                  @ check for empty fusion slot
    cmp     r0, #0
    beq     .Lpoke_union_done

    mov     r0, #0
    strb    r0, [r4, #0x124]            @ FORM_CHG_ID_ITEM_USE
    mov     r0, #12
    str     r0, [r4, #4]                @ SEQ_USE_FORM_CHANGE

.Lpoke_union_done:
    pop     {r4, r5, r6, r7, r8, pc}

.Lpoke_union_invalid:
    mov     r0, r4
    mov     r1, r5
    mov     r2, r6
    pop     {r4, r5, r6, r7, r8, lr}

.Lpoke_union_stock:
    push    {r4, r5, r6, r7, r8, r9, r10, lr}
    b       0x00006f94
.size calyrex_poke_item_union, . - calyrex_poke_item_union

/*
 * Update fusion (bag, form change data).
 */
.global calyrex_form_change_core
.type calyrex_form_change_core, %function
calyrex_form_change_core:
    ldrh    r12, [r1, #4]
    ldr     r3, =ITEM_REINS_OF_UNITY
    cmp     r12, r3
    bne     .Lform_core_stock

    push    {r4, r5, r6, r7, r8, lr}
    mov     r4, r0
    mov     r5, r1
    ldr     r0, [r5]
    bl      0x00000270                  @ read form
    cmp     r0, #0
    beq     .Lform_core_combine
    cmp     r0, #1
    cmpne   r0, #2
    bne     .Lform_core_done

    mov     r0, r4
    mov     r1, #UNION_SLOT_CALYREX
    mov     r2, r5
    mov     r3, #0
    bl      0x00007adc                  @ separate partners
    b       .Lform_core_dex

.Lform_core_combine:
    ldr     r0, [r4, #0x7c]
    bl      0x00009c80                  @ read selected position
    mov     r6, r0
    ldr     r0, [r4, #0x28]
    and     r1, r6, #0xff
    ldr     r0, [r0, #4]
    bl      0x000005e0                  @ get party member
    movs    r7, r0
    beq     .Lform_core_done

    bl      0x00000268                  @ read species
    ldr     r1, =MONS_GLASTRIER
    cmp     r0, r1
    moveq   r8, #1
    beq     .Lform_core_apply_combine
    add     r1, r1, #1                  @ Spectrier
    cmp     r0, r1
    movne   r8, #0
    moveq   r8, #2
    bne     .Lform_core_done

.Lform_core_apply_combine:
    sub     sp, sp, #8
    str     r7, [sp]
    str     r6, [sp, #4]
    mov     r0, r4
    mov     r1, #UNION_SLOT_CALYREX
    mov     r2, r5
    mov     r3, r8
    bl      0x000085a0                  @ fuse partners
    add     sp, sp, #8

.Lform_core_dex:
    ldr     r0, [r4, #0x48]
    ldr     r1, [r5]
    bl      0x00000760                  @ mark species seen

.Lform_core_done:
    pop     {r4, r5, r6, r7, r8, pc}

.Lform_core_stock:
    push    {r4, r5, r6, r7, lr}
    b       0x00007240
.size calyrex_form_change_core, . - calyrex_form_change_core

/*
 * The fusion and separation paths call the inventory swap routine directly.  Reins are a
 * single reusable item rather than a paired combine/separate key.
 */
.global calyrex_swap_my_item
.type calyrex_swap_my_item, %function
calyrex_swap_my_item:
    ldr     r12, =ITEM_REINS_OF_UNITY
    cmp     r1, r12
    bxeq    lr
    b       0x00000818                  @ swap items
.size calyrex_swap_my_item, . - calyrex_swap_my_item

.ltorg
