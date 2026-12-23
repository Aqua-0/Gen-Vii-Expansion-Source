.section .p110504,"ax"
    cmp r0, #0x53    @ Special Order dispatch and registration
.section .p110540,"ax"
    .word (0x3bf87 | (1 << (317 - 234 - 64)))    @ Special Order dispatch and registration
.section .p110de8,"ax"
    b PATCH_APPLY_SPECIAL_ORDER    @ Special Order apply_special_order
.section .p114800,"ax"
    b PATCH_SPECIAL_ORDER_MESSAGE    @ Special Order special_order_message
