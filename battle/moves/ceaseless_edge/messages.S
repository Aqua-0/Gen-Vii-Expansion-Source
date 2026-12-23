.syntax unified
.arm
.section .text.ceaseless_entry,"ax"
    bl ceaseless_spikes_with_message

/* Dedicated replacement for Ceaseless Edge's side-add call. Court Change
 * continues using the original silent helper. Same arguments/stack ABI.
 * Retail Spikes at 0xc4e84 uses effect 6 and STD message 165;
 * native side effect message routine at 0x60534 defines this command layout.
 */
.section .text.ceaseless_helper,"ax"
ceaseless_spikes_with_message:
    ldr ip, [sp]
    push {r4, r5, r6, r7, r8, r9, lr}
    sub sp, sp, #4
    mov r4, r0
    mov r5, r1
    mov r6, r2
    mov r7, r3
    mov r8, ip
    ldr r9, [sp, #36]
    mov r1, #28
    mov r2, r5
    bl BEGIN_BATTLE_EFFECT
    strb r7, [r0, #4]
    str r8, [r0, #8]
    str r9, [r0, #12]
    strb r6, [r0, #16]
    mov r5, r0
    mov r1, #1
    strb r1, [r5, #56]
    add r0, r5, #20
    mov r2, #165
    bl SET_EFFECT_MESSAGE
    add r0, r5, #20
    mov r1, r6
    bl APPEND_EFFECT_MESSAGE_ARG
    mov r0, r4
    mov r1, r5
    bl COMMIT_BATTLE_EFFECT
    add sp, sp, #4
    pop {r4, r5, r6, r7, r8, r9, pc}
