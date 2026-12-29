.syntax unified
.arm

.section .preview_site,"ax"
    b preview_alloc

.section .preview_alloc,"ax"
@ Keep large files at the high end so small objects can survive preview changes
@ without splitting the next model's texture allocation.
preview_alloc:
    cmp r2, #128
    bne allocate
    cmp r1, #0x8000
    blo allocate
    push {r0-r2, lr}
    ldr r3, [r0]
    ldr r3, [r3, #0x24]
    blx r3
    ldr r3, =0x43ff5c      @ usable size of the 4.25 MiB Box and Summary heaps
    cmp r0, r3
    pop {r0-r2, lr}
    rsbeq r2, r2, #0       @ negative alignment selects the high end
allocate:
    mov r3, #1
    b allocate_aligned
    .ltorg
