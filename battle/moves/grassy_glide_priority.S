/* The two priority calculations run before normal move registration.
 * Only attach Grassy Glide for this event. Restore the original field
 * stack and remove the factor after the caller saves its result. */
.section .p15ea8,"ax"
    bl priority_start_queued
.section .p15f08,"ax"
    bl priority_end_queued
.section .p21018,"ax"
    bl priority_start_preview
.section .p2106c,"ax"
    bl priority_end_preview

.section .priority_hooks,"ax"
priority_start_queued:
    ldr     ip, =803
    cmp     r5, ip
    bne     SAVE_EVENT_FIELDS
    ldr     r0, [sp, #0x34]
    mov     r1, r5
    b       attach_for_priority
priority_start_preview:
    ldr     ip, =803
    cmp     r7, ip
    bne     SAVE_EVENT_FIELDS
    mov     r0, r6
    mov     r1, r7
attach_for_priority:
    push    {r4-r6, lr}
    mov     r4, r0
    mov     r5, r1
    mov     r1, #12
    bl      READ_BATTLER_FIELD
    mov     r2, r0
    mov     r1, r5
    mov     r0, r4
    bl      REGISTER_PRIORITY_MOVE
    pop     {r4-r6, lr}
    b       SAVE_EVENT_FIELDS

priority_end_queued:
    ldr     ip, =803
    cmp     r5, ip
    bne     RESTORE_EVENT_FIELDS
    ldr     r0, [sp, #0x34]
    mov     r1, r5
    b       detach_after_priority
priority_end_preview:
    ldr     ip, =803
    cmp     r7, ip
    bne     RESTORE_EVENT_FIELDS
    mov     r0, r6
    mov     r1, r7
detach_after_priority:
    push    {r0, r1, r2, lr}
    bl      RESTORE_EVENT_FIELDS
    pop     {r0, r1, r2, lr}
    b       REMOVE_PRIORITY_MOVE
    .ltorg
