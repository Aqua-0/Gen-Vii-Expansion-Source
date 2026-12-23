.syntax unified
.arm
@ Four model slots share the battle budget with a reserve that grows
@ when trainer positions are empty. Move 320 KiB per slot only when
@ the reserve can fund all four and still retain at least 64 KiB.
.section .budget_site,"ax"
    b model_budget
.section .budget,"ax"
model_budget:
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
    str r0, [sp, #0x58]
    cmp r10, #0
    b reserve_check_resume
.section .keep_size,"ax"
    nop                         @ skip clearing the explicit size
.section .final_size,"ax"
    nop                         @ all choices already include retail's adjustment
