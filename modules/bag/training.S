.syntax unified
.arm
.text
    b       check_training
    b       open_training
    b       select_training

.equ PATCH_ITEM, 888
.equ MOCHI, 890
.equ MINT, 891
.equ PAGE, 0x9e
.equ PARTY_RECORD, 0x10c
.equ ACTIVE_ITEM, 0x110

.macro filter other
    sub     ip, r1, #PATCH_ITEM
    cmp     ip, #3
    bhi     \other
    cmp     ip, #1
    beq     \other
.endm

check_training:
    filter  0x16000
    push    {r4, lr}
    mov     r0, r2
    mov     r1, #2
    bl      0x700
    cmp     r0, #0
    moveq   r0, #1
    movne   r0, #0
    pop     {r4, pc}

/* Keep the party pointer and page in the form-change menu's idle workspace. */
open_training:
    filter  0x16064
    push    {r4-r8, lr}
    mov     r4, r0
    str     r1, [r4, #ACTIVE_ITEM]
    str     r2, [r4, #PARTY_RECORD]
    mov     r0, #0
    strb    r0, [r4, #PAGE]
    mov     r0, #0x4d00
    strh    r0, [r4, #0x9c]
    mov     r0, #1
    str     r0, [r4, #4]
    sub     r0, r1, #PATCH_ITEM
    cmp     r0, #3
    beq     show_page
    cmp     r0, #0
    moveq   r0, #27
    movne   r0, #28
    b       prompt

show_page:
    ldrb    r5, [r4, #PAGE]
    add     r5, r5, r5, lsl #2
    add     r6, r5, #5
1:
    mov     r0, r5
    mov     r1, #0
    bl      add_choice
    add     r5, r5, #1
    cmp     r5, r6
    blo     1b
    mov     r0, #25
prompt:
    mov     r1, #0
    bl      add_choice
    mov     r0, #26
    mov     r1, #1
    bl      add_choice
start_menu:
    mov     r0, r4
    mov     r1, #0
    mov     r2, #0
    bl      0xa730
    pop     {r4-r8, pc}

select_training:
    ldrh    ip, [r0, #0x9c]
    cmp     ip, #0x4d00
    bne     stock_select
    ldr     ip, [r0, #ACTIVE_ITEM]
    sub     ip, ip, #PATCH_ITEM
    cmp     ip, #3
    bhi     stock_select
    cmp     ip, #1
    beq     stock_select
    push    {r4-r8, lr}
    mov     r4, r0
    mov     r5, r1
    mov     r6, ip
    ldr     r7, [r4, #PARTY_RECORD]
    ldr     r0, [r4, #0x98]
    mov     r1, #1
    bl      0x690
    ldrb    r8, [r4, #PAGE]
    cmp     r8, #5
    bhs     finish
    cmp     r6, #3
    bne     consumable
    cmp     r5, #5
    bhi     finish
    blo     apply_mint
    add     r8, r8, #1
    cmp     r8, #5
    moveq   r8, #0
    strb    r8, [r4, #PAGE]
    b       show_page
stock_select:
    push    {r3-r7, lr}
    b       0x59cc

apply_mint:
    mov     r0, r7
    bl      0x9a8
    mov     r6, r0
    add     r1, r8, r8, lsl #2
    add     r1, r1, r5
    mov     r0, r7
    ldr     ip, =training_api+12
    blx     ip
    mov     r0, r7
    mov     r1, r6
    bl      0x9b0
    b       success

consumable:
    cmp     r5, #0
    bne     finish
    ldr     r0, [r4, #0x3c]
    ldr     r1, [r4, #ACTIVE_ITEM]
    bl      0x968
    cmp     r0, #0
    beq     no_effect
    cmp     r6, #0
    bne     reset_effort
    mov     r0, r7
    bl      0x268
    mov     r5, r0
    mov     r0, r7
    bl      0x270
    mov     r1, r0
    mov     r0, r5
    bl      0x908
    mov     r0, #28
    bl      0x920
    mov     r5, r0
    cmp     r5, #0
    beq     no_effect
    mov     r0, #26
    bl      0x920
    cmp     r0, r5
    beq     no_effect
    mov     r0, r7
    ldr     ip, =training_api+4
    blx     ip
    cmp     r0, #2
    moveq   r1, #0
    movne   r1, #2
    mov     r0, r7
    ldr     ip, =training_api
    blx     ip
    b       consume

reset_effort:
    mov     r6, #0
1:
    mov     r0, r7
    mov     r1, r5
    bl      0x7f0
    cmp     r0, #0
    beq     2f
    mov     r6, #1
    mov     r0, r7
    mov     r1, r5
    mov     r2, #0
    ldr     ip, =training_api+8
    blx     ip
2:
    add     r5, r5, #1
    cmp     r5, #6
    blo     1b
    cmp     r6, #0
    beq     no_effect
consume:
    mov     r0, r4
    ldr     r1, [r4, #ACTIVE_ITEM]
    mov     r2, #1
    bl      0xaa10                 @ remove one and rebuild the visible pocket
success:
    mov     r0, #29
    b       result
no_effect:
    mov     r0, #30
result:
    mov     r1, #1
    bl      add_choice
    mov     r0, #5
    strb    r0, [r4, #PAGE]
    b       start_menu
finish:
    mov     r0, #0
    str     r0, [r4, #0x9c]
    str     r0, [r4, #PARTY_RECORD]
    str     r0, [r4, #ACTIVE_ITEM]
    mov     r1, #1
    str     r1, [r4, #4]
    ldr     r0, [r4, #0x70]
    bl      0xa5e4
    mov     r0, r4
    bl      0x4d60
    pop     {r4-r8, pc}

/* The menu copies a UTF-16 string from a temporary string buffer. */
add_choice:
    push    {r4, lr}
    sub     sp, sp, #88
    adr     r2, labels
    add     r2, r2, r0, lsl #5
    add     r3, sp, #24
    mov     r0, #0
1:
    ldrb    ip, [r2, r0]
    strh    ip, [r3], #2
    cmp     ip, #0
    addne   r0, r0, #1
    bne     1b
    strh    r0, [sp, #14]
    mov     r0, #32
    strh    r0, [sp, #12]
    mov     r0, #1
    str     r0, [sp, #16]
    add     r0, sp, #24
    str     r0, [sp, #8]
    mov     r0, #0
    str     r0, [sp]
    str     r0, [sp, #4]
    mov     r2, r1
    mov     r3, r1
    add     r1, sp, #4
    ldr     r0, [r4, #0x98]
    bl      0x748
    add     sp, sp, #88
    pop     {r4, pc}

.ltorg
.balign 32
labels:
.macro choice name
    .asciz "\name"
    .balign 32
.endm
    choice "Hardy"
    choice "Lonely"
    choice "Brave"
    choice "Adamant"
    choice "Naughty"
    choice "Bold"
    choice "Docile"
    choice "Relaxed"
    choice "Impish"
    choice "Lax"
    choice "Timid"
    choice "Hasty"
    choice "Serious"
    choice "Jolly"
    choice "Naive"
    choice "Modest"
    choice "Mild"
    choice "Quiet"
    choice "Bashful"
    choice "Rash"
    choice "Calm"
    choice "Gentle"
    choice "Sassy"
    choice "Careful"
    choice "Quirky"
    choice "Next page"
    choice "Cancel"
    choice "Change Ability"
    choice "Reset effort"
    choice "Done"
    choice "No effect"
