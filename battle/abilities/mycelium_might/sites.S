.section .p112480,"ax"
@ Mycelium Might remember selected move category
b mycelium_choose
.section .p1124b8,"ax"
@ Mycelium Might special priority
b mycelium_order
.section .p1124c8,"ax"
@ Mycelium Might read UM special priority
mov r0,#17
.section .p1124d8,"ax"
@ Mycelium Might write UM special priority
mov r0,#17
