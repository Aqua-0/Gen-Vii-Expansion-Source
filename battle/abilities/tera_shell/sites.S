@ Supply the move category alongside the attacker for the affinity event.
@ The move record in r10 stores type at +6 and category at +7.
.section .tera_shell_affinity,"ax"
    ldrb    r1, [r8, #0x19]
    mov     r0, #3
    bl      SET_FIXED_EVENT_FIELD
    ldrb    r1, [r10, #7]
    mov     r0, #30
    bl      SET_FIXED_EVENT_FIELD
