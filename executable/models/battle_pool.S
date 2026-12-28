.syntax unified
.arm

@ Four occupied trainer positions leave only the retail-sized model heaps.
@ Share their data budget, keeping a separate graphics allocation per slot.
.section .pool_create,"ax"
    ldr sl, [pc, #0xa0]         @ retail heap name
    mov r4, #0
    mov sb, #0
    ldr r0, [r5, #0x10]
    cmp r0, #0
    ble create_done
    cmp r0, #4
    cmpeq r7, #0x330000
    moveq r7, #0xcc0000
next_slot:
    ldr r0, [r5, #0x64]
    strb sb, [r0, r4]
    cmp r4, #1
    @ Individual slots top out at 8 MiB. Larger sizes are shared pools.
    cmphs r7, #0xcc0000
    ldrhs r0, [r5, #0x5c]
    ldrhs r0, [r0]
    bhs store_heap
    mov r2, r7
    mov r3, #0
    mvn r1, #1
    mov r0, r8
    stm sp, {sb, sl}
    bl create_heap
store_heap:
    ldr r1, [r5, #0x5c]
    str r0, [r1, r4, lsl #2]
    ldrb r0, [r6, #3]
    cmp r0, #0
    beq store_vram
    ldr r0, [r5, #0xc]
    mov r3, #0x80
    mov r2, #0x60000
    ldr r1, [r0]
    ldr ip, [r1, #0x14]
    ldr r1, [r6, #8]
    blx ip
store_vram:
    ldr r1, [r5, #0x60]
    str r0, [r1, r4, lsl #2]
    add r4, r4, #1
    ldr r0, [r5, #0x10]
    cmp r0, r4
    bgt next_slot

@ Shared data pointers cannot identify the slot being returned. Match the
@ graphics buffer instead so out-of-order switches free the right slot.
.section .pool_release,"ax"
    ldr ip, [r5, #0x10]
    mov r0, #0
    cmp ip, #0
    ble release_done
    ldr r2, [r5, #0x64]
    add r1, r4, #0x1000
    cmp ip, #4
    bne find_slot
    ldr r7, [r3]
    ldr r8, [r3, #4]
    cmp r7, r8
    ldreq r3, [r5, #0x60]
    addeq r1, r1, #8
find_slot:
    ldrb r7, [r2, r0]
    cmp r7, #1
    ldreq r7, [r3, r0, lsl #2]
    ldreq r8, [r1, #0x21c]
    cmpeq r7, r8
    strbeq r6, [r2, r0]
    beq release_done
    add r0, r0, #1
    cmp ip, r0
    bgt find_slot
    b release_done

@ Release every graphics buffer but destroy consecutive identical heaps once.
.section .pool_destroy,"ax"
    mov r6, #0
free_slot:
    ldr r0, [r5, #0x60]
    ldr r1, [r0, r4, lsl #2]
    cmp r1, #0
    ldrne r0, [r5, #0xc]
    ldrne r2, [r0]
    ldrne r2, [r2, #0x1c]
    blxne r2
    ldr r0, [r5, #0x5c]
    ldr r0, [r0, r4, lsl #2]
    cmp r0, r6
    mov r6, r0
    blne destroy_heap
    ldr r0, [r5, #0x10]
    add r4, r4, #1
    cmp r0, r4
    bgt free_slot
    ldr r0, [r5, #0x60]
    bl free_array
    ldr r0, [r5, #0x5c]
    bl free_array
    ldr r0, [r5, #0x64]
    bl free_array
