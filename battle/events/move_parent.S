effect_parent:
    mov     r0, r4
    mov     r1, r5
    mov     r2, r6
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, r8, r9, r10, r11, lr}
    b       damage_event_dispatch

effect_done:
    add     sp, sp, #4
    pop     {r4, r5, r6, r7, r8, r9, r10, r11, pc}
