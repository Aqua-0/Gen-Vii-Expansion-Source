/* Choose Judgment's type against the final target. The move preview and
 * AI use the same matchup calculation without committing a form change. */
    .equ MOVE_JUDGMENT,              449
    .equ SPECIES_ARCEUS,                493
    .equ ITEM_LEGEND_PLATE,            892
    .equ ABILITY_MULTITYPE,            121
    .equ BPP_ABILITY_EFFECTIVE,         17

    .equ TYPE_FIRST_NON_NORMAL,      1
    .equ TYPE_FAIRY,                17
    .equ TYPE_NULL,                 18
    .equ AFFINITY_NEUTRAL,                7

    .equ SC_OP_CHANGE_TYPE,         24
    .equ SC_ACT_CHANGE_FORM,           105
    .equ EXTYPE_CAUSE_NONE,              0

    .equ BPP_SPECIES_OFFSET,           0x0c
    .equ BPP_ITEM_OFFSET,             0x12
    .equ BPP_ID_OFFSET,               0x19
    .equ BPP_TURN_COUNT_OFFSET,      0x240
    .equ BPP_EX_TYPE_CAUSE_OFFSET,   0x1e8

    .equ MOVE_DATA_USER_TYPE_OFFSET,  0x04
    .equ MOVE_DATA_MOVE_TYPE_OFFSET,  0x06

    .section .text.legend_plate, "ax", %progbits
    .balign 4

    .global legend_plate_DetermineType
    .type legend_plate_DetermineType, %function
legend_plate_DetermineType:
    push    {r4, r5, r6, r7, lr}
    sub     sp, sp, #4
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2

    cmp     r5, #0
    beq     .Ldetermine_fail
    cmp     r6, #0
    beq     .Ldetermine_fail

    ldr     ip, =MOVE_JUDGMENT
    cmp     r3, ip
    bne     .Ldetermine_fail

    ldrh    r0, [r5, #BPP_SPECIES_OFFSET]
    ldr     ip, =SPECIES_ARCEUS
    cmp     r0, ip
    bne     .Ldetermine_fail

    ldrh    r0, [r5, #BPP_ITEM_OFFSET]
    ldr     ip, =ITEM_LEGEND_PLATE
    cmp     r0, ip
    bne     .Ldetermine_fail

    mov     r0, r5
    mov     r1, #BPP_ABILITY_EFFECTIVE
    bl      plate_read_field
    cmp     r0, #ABILITY_MULTITYPE
    bne     .Ldetermine_fail

    cmp     r4, #0
    beq     .Ldetermine_choose
    mov     r0, r4
    ldrb    r1, [r5, #BPP_ID_OFFSET]
    bl      plate_usable
    cmp     r0, #0
    beq     .Ldetermine_fail

.Ldetermine_choose:
    mov     r0, r5
    mov     r1, r6
    bl      legend_plate_ChooseType
    b       .Ldetermine_return

.Ldetermine_fail:
    mov     r0, #0

.Ldetermine_return:
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, pc}
    .size legend_plate_DetermineType, .-legend_plate_DetermineType

    .global legend_plate_ChooseType
    .type legend_plate_ChooseType, %function
/* Compare damage across distinct target types, then defensive matchups. */
legend_plate_ChooseType:
    push    {r4, r5, r6, r7, r8, r9, r10, r11, lr}
    sub     sp, sp, #20
    str     r0, [sp, #0]
    str     r1, [sp, #4]

    mov     r0, r1
    bl      plate_get_type
    mov     r4, r0

    ldr     r0, [sp, #0]
    add     r1, r0, #0x200
    ldrh    r9, [r1, #0x40]
    and     r9, r9, #0xff
    ldrb    r1, [r0, #BPP_ID_OFFSET]
    add     r9, r9, r1
    ldr     r0, [sp, #4]
    ldrb    r1, [r0, #BPP_ID_OFFSET]
    add     r9, r9, r1
.Lseed_modulo:
    cmp     r9, #17
    subhs   r9, r9, #17
    bhs     .Lseed_modulo
    add     r9, r9, #TYPE_FIRST_NON_NORMAL

    mov     r10, #17
    mov     r5, #0

.Lcandidate_loop:

    mov     r0, r9
    and     r1, r4, #0x1f
    bl      plate_affinity
    str     r0, [sp, #8]

    mov     r1, r4, lsr #5
    and     r1, r1, #0x1f
    cmp     r1, #TYPE_NULL
    beq     .Lcandidate_extra
    and     r2, r4, #0x1f
    cmp     r1, r2
    beq     .Lcandidate_extra
    mov     r0, r9
    bl      plate_affinity
    mov     r1, r0
    ldr     r0, [sp, #8]
    bl      plate_combine
    str     r0, [sp, #8]

.Lcandidate_extra:

    mov     r1, r4, lsr #10
    and     r1, r1, #0x1f
    cmp     r1, #TYPE_NULL
    beq     .Lcandidate_defence
    and     r2, r4, #0x1f
    cmp     r1, r2
    beq     .Lcandidate_defence
    mov     r2, r4, lsr #5
    and     r2, r2, #0x1f
    cmp     r1, r2
    beq     .Lcandidate_defence
    mov     r0, r9
    bl      plate_affinity
    mov     r1, r0
    ldr     r0, [sp, #8]
    bl      plate_combine
    str     r0, [sp, #8]

.Lcandidate_defence:
    ldr     r11, [sp, #8]

    and     r0, r4, #0x1f
    mov     r1, r9
    bl      plate_affinity
    str     r0, [sp, #12]

    mov     r0, r4, lsr #5
    and     r0, r0, #0x1f
    cmp     r0, #TYPE_NULL
    beq     .Lsecondary_neutral
    and     r2, r4, #0x1f
    cmp     r0, r2
    beq     .Lsecondary_neutral
    mov     r1, r9
    bl      plate_affinity
    str     r0, [sp, #16]
    b       .Lcompare_candidate

.Lsecondary_neutral:
    mov     r0, #AFFINITY_NEUTRAL
    str     r0, [sp, #16]

.Lcompare_candidate:
    cmp     r5, #0
    beq     .Lreplace_best
    cmp     r11, r6
    bhi     .Lreplace_best
    blo     .Lnext_candidate
    ldr     r0, [sp, #12]
    cmp     r0, r7
    blo     .Lreplace_best
    bhi     .Lnext_candidate
    ldr     r0, [sp, #16]
    cmp     r0, r8
    bhs     .Lnext_candidate

.Lreplace_best:
    mov     r5, r9
    mov     r6, r11
    ldr     r7, [sp, #12]
    ldr     r8, [sp, #16]

.Lnext_candidate:
    add     r9, r9, #1
    cmp     r9, #18
    moveq   r9, #TYPE_FIRST_NON_NORMAL
    subs    r10, r10, #1
    bne     .Lcandidate_loop

    mov     r0, r5
    add     sp, sp, #20
    pop     {r4, r5, r6, r7, r8, r9, r10, r11, pc}
    .size legend_plate_ChooseType, .-legend_plate_ChooseType

    .global legend_plate_OverrideMoveData
    .type legend_plate_OverrideMoveData, %function
legend_plate_OverrideMoveData:
    push    {r4, r5, r6, r7, lr}
    sub     sp, sp, #4
    mov     r4, r3
    cmp     r4, #0
    beq     .Loverride_none
    ldrh    r3, [r4]
    bl      legend_plate_DetermineType
    movs    r5, r0
    beq     .Loverride_return
    orr     r1, r5, r5, lsl #5
    orr     r1, r1, #0x4800
    strh    r1, [r4, #MOVE_DATA_USER_TYPE_OFFSET]
    strb    r5, [r4, #MOVE_DATA_MOVE_TYPE_OFFSET]
    mov     r0, r5
    b       .Loverride_return

.Loverride_none:
    mov     r0, #0
.Loverride_return:
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, pc}
    .size legend_plate_OverrideMoveData, .-legend_plate_OverrideMoveData

    .global legend_plate_RuntimeHook
    .type legend_plate_RuntimeHook, %function
/* Apply the selected type and queue both form and type updates. */
legend_plate_RuntimeHook:
    push    {r4, r5, r6, r7, r8, r9, r10, r11, lr}
    sub     sp, sp, #4

    ldr     r0, [r8, #0x94]
    cmp     r0, #0
    beq     .Lruntime_done
    ldr     r2, [r0]
    cmp     r2, #0
    beq     .Lruntime_done
    ldr     r3, [r5]
    cmp     r3, #0
    beq     .Lruntime_done
    ldrh    r3, [r3]
    mov     r0, r4
    mov     r1, r6
    bl      legend_plate_DetermineType
    movs    r7, r0
    beq     .Lruntime_done

    mov     r0, r6
    mov     r1, r7
    mov     r2, #0
    bl      plate_set_form

    orr     r8, r7, r7, lsl #5
    orr     r8, r8, #0x4800
    mov     r0, r6
    mov     r1, r8
    mov     r2, #EXTYPE_CAUSE_NONE
    bl      plate_set_type

    ldr     r0, [r5]
    strh    r8, [r0, #MOVE_DATA_USER_TYPE_OFFSET]
    strb    r7, [r0, #MOVE_DATA_MOVE_TYPE_OFFSET]

    sub     sp, sp, #8
    mov     ip, #0
    str     ip, [sp]
    ldr     r0, [r4, #0x0c]
    mov     r1, #SC_ACT_CHANGE_FORM
    ldrb    r2, [r6, #BPP_ID_OFFSET]
    mov     r3, r7
    bl      plate_command

    str     r8, [sp]
    ldr     r0, [r4, #0x0c]
    mov     r1, #SC_OP_CHANGE_TYPE
    ldrb    r2, [r6, #BPP_ID_OFFSET]
    mov     r3, #EXTYPE_CAUSE_NONE
    bl      plate_command
    add     sp, sp, #8

.Lruntime_done:
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, r8, r9, r10, r11, lr}

    ldr     r0, [sp, #0x5c]
    bx      lr
    .size legend_plate_RuntimeHook, .-legend_plate_RuntimeHook

    .global legend_plate_UnremovableHook
    .type legend_plate_UnremovableHook, %function
legend_plate_UnremovableHook:
    ldr     ip, =ITEM_LEGEND_PLATE
    cmp     r0, ip
    moveq   r0, #1
    bxeq    lr
    b       plate_stock_check
    .size legend_plate_UnremovableHook, .-legend_plate_UnremovableHook

    .global legend_plate_AiAffinityHook
    .type legend_plate_AiAffinityHook, %function
legend_plate_AiAffinityHook:
    push    {r4, r5, r6, r7, lr}
    sub     sp, sp, #4
    mov     r0, r4
    mov     r1, r8
    mov     r2, r5
    add     r3, sp, #0x20
    bl      legend_plate_OverrideMoveData
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, lr}
    mov     r0, #0
    bx      lr
    .size legend_plate_AiAffinityHook, .-legend_plate_AiAffinityHook

    .global legend_plate_AiCanBenchHook
    .type legend_plate_AiCanBenchHook, %function
legend_plate_AiCanBenchHook:
    push    {r4, r5, r6, r7, lr}
    sub     sp, sp, #4
    mov     r0, r5
    ldr     r1, [sp, #0x28]
    ldr     r2, [sp, #0x20]
    add     r3, sp, #0x50
    bl      legend_plate_OverrideMoveData
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, lr}
    mov     r0, #0
    bx      lr
    .size legend_plate_AiCanBenchHook, .-legend_plate_AiCanBenchHook

    .global legend_plate_AiDamageAffinityHook
    .type legend_plate_AiDamageAffinityHook, %function
legend_plate_AiDamageAffinityHook:
    push    {r4, r5, r6, r7, lr}
    sub     sp, sp, #4
    mov     r0, r4
    mov     r1, fp
    mov     r2, r6
    add     r3, sp, #0x58
    bl      legend_plate_OverrideMoveData
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, lr}
    add     r0, sp, #8
    bx      lr
    .size legend_plate_AiDamageAffinityHook, .-legend_plate_AiDamageAffinityHook

    .global legend_plate_AiDamageParamHook
    .type legend_plate_AiDamageParamHook, %function
legend_plate_AiDamageParamHook:
    push    {r4, r5, r6, r7, lr}
    sub     sp, sp, #4
    mov     r0, r4
    ldr     r1, [sp, #0x34]
    ldr     r2, [sp, #0x30]
    add     r3, sp, #0x38
    bl      legend_plate_OverrideMoveData
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, lr}
    add     r1, sp, #0x38
    bx      lr
    .size legend_plate_AiDamageParamHook, .-legend_plate_AiDamageParamHook

    .global legend_plate_AiDamageCallHook
    .type legend_plate_AiDamageCallHook, %function
/* Restore the simulated user after the damage estimate. */
legend_plate_AiDamageCallHook:
    push    {r4, r5, r6, r7, r8, r9, r10, r11, lr}
    sub     sp, sp, #28
    mov     r4, r0
    mov     r5, r1
    mov     r6, r2
    mov     r7, r3

    ldrh    r3, [r7]
    mov     r0, r4
    mov     r1, r5
    mov     r2, r6
    bl      legend_plate_DetermineType
    mov     r9, r0
    cmp     r9, #0
    beq     .Ldamage_call_stock

    mov     r0, r5
    bl      plate_get_type
    mov     r8, r0
    add     ip, r5, #0x100
    ldrh    r11, [ip, #0xe8]
    orr     r1, r9, r9, lsl #5
    orr     r1, r1, #0x4800
    mov     r0, r5
    mov     r2, #EXTYPE_CAUSE_NONE
    bl      plate_set_type

.Ldamage_call_stock:

    ldr     ip, [sp, #64]
    str     ip, [sp, #0]
    ldr     ip, [sp, #68]
    str     ip, [sp, #4]
    ldr     ip, [sp, #72]
    str     ip, [sp, #8]
    ldr     ip, [sp, #76]
    str     ip, [sp, #12]
    ldr     ip, [sp, #80]
    str     ip, [sp, #16]
    ldr     ip, [sp, #84]
    str     ip, [sp, #20]
    mov     r0, r4
    mov     r1, r5
    mov     r2, r6
    mov     r3, r7
    bl      plate_damage
    mov     r10, r0

    cmp     r9, #0
    beq     .Ldamage_return
    mov     r0, r5
    mov     r1, r8
    mov     r2, r11
    bl      plate_set_type

.Ldamage_return:
    mov     r0, r10
    add     sp, sp, #28
    pop     {r4, r5, r6, r7, r8, r9, r10, r11, pc}
    .size legend_plate_AiDamageCallHook, .-legend_plate_AiDamageCallHook

    .global legend_plate_UITypeHook
    .type legend_plate_UITypeHook, %function
/* Preview the first available opposing target. */
legend_plate_UITypeHook:
    push    {r4, r5, r6, r7, r8, r9, r10, r11, lr}
    sub     sp, sp, #12
    str     r8, [sp, #0]
    str     sl, [sp, #4]
    str     fp, [sp, #8]

    ldr     r6, [r4, #0x1c]
    cmp     r6, #0
    beq     .Lui_default
    ldr     r6, [r6, #0x14]
    cmp     r6, #0
    beq     .Lui_default
    ldr     r7, [r6, #0x6c]
    ldr     r10, [r6, #0x70]
    cmp     r7, #0
    beq     .Lui_default
    cmp     r10, #0
    beq     .Lui_default

    ldr     r8, [r7]
    cmp     r8, #0
    beq     .Lui_default
    ldr     r9, [r8, #4]

.Lui_target_loop:
    cmp     r9, r8
    beq     .Lui_default
    mov     r0, r10
    ldrb    r1, [r9, #8]
    ldr     ip, [r0]
    ldr     ip, [ip, #0x2c]
    blx     ip
    movs    r11, r0
    beq     .Lui_next_target
    bl      plate_fainted
    cmp     r0, #0
    beq     .Lui_target_found

.Lui_next_target:
    ldr     r9, [r9, #4]
    b       .Lui_target_loop

.Lui_target_found:
    mov     r0, #0
    ldr     r1, [sp, #8]
    mov     r2, r11
    ldr     r3, [sp, #0]
    bl      legend_plate_DetermineType
    cmp     r0, #0
    bne     .Lui_store

.Lui_default:
    ldr     r0, [sp, #4]

.Lui_store:
    strb    r0, [r5, #21]
    add     sp, sp, #12
    pop     {r4, r5, r6, r7, r8, r9, r10, r11, pc}
    .size legend_plate_UITypeHook, .-legend_plate_UITypeHook

    .ltorg

.section .plate_RuntimeHook,"ax"
    bl      legend_plate_RuntimeHook

.section .plate_UnremovableHook,"ax"
    bl      legend_plate_UnremovableHook

.section .plate_AiAffinityHook,"ax"
    bl      legend_plate_AiAffinityHook

.section .plate_AiCanBenchHook,"ax"
    bl      legend_plate_AiCanBenchHook

.section .plate_AiDamageAffinityHook,"ax"
    bl      legend_plate_AiDamageAffinityHook

.section .plate_AiDamageParamHook,"ax"
    bl      legend_plate_AiDamageParamHook

.section .plate_AiDamageCallHook,"ax"
    bl      legend_plate_AiDamageCallHook

.section .plate_UITypeHook,"ax"
    bl      legend_plate_UITypeHook
