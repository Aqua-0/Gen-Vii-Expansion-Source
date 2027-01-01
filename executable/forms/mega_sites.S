.section .p21e430,"ax"
    b COUNT_FORM_ROUTES    @ MEGA FORMS
.section .p3abe68,"ax"
    bl LOAD_FORM_ROUTES    @ MEGA FORMS

@ Save the species returned by the Primal check without changing its flags.
.section .party_species,"ax"
    mov r10, r0

@ Only a Mega destination needs reverting. Its source can itself be a form.
.section .party_mega,"ax"
    mov r0, r6
    bl PARTY_FORM
    orr r0, r10, r0, lsl #11
    ldr r2, 2f
1:
    ldrh r1, [r2], #4
    cmp r1, r0
    blo 1b
    bne 3f
    ldrb r1, [r2, #-2]
    mov r0, r6
    bl PARTY_CHANGE_FORM
    b 3f
2:
    .word MEGA_SOURCES
3:
