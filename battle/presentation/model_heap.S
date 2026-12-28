.syntax unified
.arm
@ Four model slots share the battle budget with a reserve that grows
@ when trainer positions are empty. Move 320 KiB per slot only when
@ the reserve can fund all four and still retain at least 64 KiB.
@ Only a local Royal with one player and three NPCs has this budget.
@ Check the rule too, since Multi Battles can have the same trainers.
.section .royal_site,"ax"
    b royal_budget
.section .royal,"ax"
royal_budget:
    ldr r0, =0x408000
    cmp r6, r0
    bne trainer_done
    ldr r0, [sp, #0x38]
    ldr r1, =0x675000
    cmp r0, r1
    bne trainer_done
    ldr r0, [r4]
    ldr r1, [r0, #0x90]
    mov r0, r4
    blx r1
    cmp r0, #2
    bne trainer_done
    @ Move 1536 KiB from trainers, 448 KiB from the arena and
    @ 1280 KiB from temporary storage into the model reserve.
    sub r6, r6, #0x180000
    sub r7, r7, #0x70000
    ldr r0, [sp, #0x38]
    sub r0, r0, #0x140000
    str r0, [sp, #0x38]
    add r10, r10, #0x330000
trainer_done:
    ldr r0, [r4, #0x10]
    mov r3, #0
    mov r2, r6
    b trainer_resume
    .ltorg
.section .budget_site,"ax"
    b model_budget
.section .budget,"ax"
model_budget:
    @ Only the Royal allocation has this reserve after special costs.
    ldr r0, =0x363000
    cmp r10, r0
    moveq r0, #0x1000000
    subeq r10, r10, #0x340000
    beq store_size
    mov r0, #0x330000
    cmp r10, #0x150000
    subge r10, r10, #0x140000
    movge r0, #0x380000
    @ Spend another 512 KiB per slot only if the remaining reserve
    @ covers all four upgrades and the same 64 KiB margin.
    cmp r10, #0x210000
    subge r10, r10, #0x200000
    movge r0, #0x400000
    @ This stack word belongs to the model options later in this same
    @ initialization frame. Preserve it through the explicit size lookup.
store_size:
    str r0, [sp, #0x58]
    cmp r10, #0
    b reserve_check_resume
    .ltorg
.section .keep_size,"ax"
    nop                         @ skip clearing the explicit size
.section .final_size,"ax"
    nop                         @ all choices already include retail's adjustment
