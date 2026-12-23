    .syntax unified
    .arch armv6k
    .arm

    .equ MONSNO_XERNEAS,                    716
    .equ MONSNO_TERAPAGOS,                  1024

    .equ RUNTIME_NEUTRALIZING_GAS,          256
    .equ RUNTIME_ACTIVE_POKE_ID_COUNT,       24
    .equ RUNTIME_MAX_FRONT_POKEMON,          4
    .equ RUNTIME_HEM_OFFSET,                 0x1d24

    .section .text.runtime_fixes, "ax", %progbits
    .balign 4

    .global runtime_form_reset_terapagos
    .type runtime_form_reset_terapagos, %function
runtime_form_reset_terapagos:
    cmp     r0, #MONSNO_TERAPAGOS
    bne     1f
    mov     r0, r7
    bl      READ_PARTY_FORM
    cmp     r0, #0
    beq     BATTLE_RESULT_NEXT_MON
    mov     r0, r7
    mov     r1, #0
    bl      CHANGE_PARTY_FORM
    b       BATTLE_RESULT_NEXT_MON
1:
    cmp     r0, #MONSNO_XERNEAS
    b       BATTLE_RESULT_FORM_RESET_CONTINUE
    .size runtime_form_reset_terapagos, .-runtime_form_reset_terapagos
