.syntax unified
.arm

@ r4 selects a record with a stride of 0x80 bytes. The patch reuses
@ the space occupied by the retail index check and register clears.
@ r0 points 0x4c bytes into the record after the address calculation.
.section .thin_outlines,"ax"
    ldr r6, [r0, #0xe8]
    add r0, r6, r4, lsl #7
    add r0, r0, #0x4c

@ Store the float bit patterns directly. Other records are left unchanged.
    mov r2, #0xbb000000         @ -1/512
    cmp r4, #1
    streq r2, [r0, #0x64]
    sub r2, r2, #0x800000       @ 0xba800000 = -1/1024
    cmp r4, #2
    streq r2, [r0, #0x68]
    cmp r0, #0                  @ Restore the zero flag for the next ldrne
