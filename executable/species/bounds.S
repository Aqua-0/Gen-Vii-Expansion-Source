.section .p21c948,"ax"
    .word 1027    @ SPECIES LIMITS
.section .p21c9cc,"ax"
    .word 1027    @ SPECIES LIMITS
.section .p21cc10,"ax"
    mov r4, r1    @ SPECIES LIMITS
.section .p21cc18,"ax"
    cmp r4, #0x400    @ SPECIES LIMITS
.section .p21cc1c,"ax"
    subhs r1, r4, #0x400    @ SPECIES LIMITS
.section .p21cc20,"ax"
    cmphs r1, #2    @ SPECIES LIMITS
.section .p21cc34,"ax"
    mov r0, r0    @ SPECIES LIMITS
.section .p21ccb4,"ax"
    mov r4, r0    @ SPECIES LIMITS
.section .p21ccb8,"ax"
    cmp r4, #0x400    @ SPECIES LIMITS
.section .p21ccbc,"ax"
    subhs r0, r4, #0x400    @ SPECIES LIMITS
.section .p21ccc0,"ax"
    cmphs r0, #2    @ SPECIES LIMITS
.section .p21ccd0,"ax"
    mov r0, r0    @ SPECIES LIMITS
.section .p21d278,"ax"
    mov r4, r0    @ SPECIES LIMITS
.section .p21d27c,"ax"
    cmp r4, #0x400    @ SPECIES LIMITS
.section .p21d284,"ax"
    sub r0, r4, #0x400    @ SPECIES LIMITS
.section .p21d288,"ax"
    cmp r0, #2    @ SPECIES LIMITS
.section .p21d28c,"ax"
    blo SPECIES_CHECK_RESUME    @ SPECIES LIMITS
.section .p21d290,"ax"
    mov r0, r0    @ SPECIES LIMITS
@ The update copies r2 into r1 before the range check. Both still hold
@ the species here. The 1.2 linker maps leave that extra copy intact.
.section .p21eb40,"ax"
    mov r5, r0    @ SPECIES LIMITS
.section .p21eb44,"ax"
    cmp r2, #0x400    @ SPECIES LIMITS
.section .p21eb48,"ax"
    subhs r0, r2, #0x400    @ SPECIES LIMITS
.section .p21eb4c,"ax"
    cmphs r0, #2    @ SPECIES LIMITS
.section .p21eb74,"ax"
    mov r0, r0    @ SPECIES LIMITS
