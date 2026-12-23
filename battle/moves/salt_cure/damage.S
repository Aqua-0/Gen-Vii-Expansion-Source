.syntax unified
.arm

/* USUM retail Bind at 0xb28f0..0xb29a4 establishes the compact damage ABI:
 * cause +4 (u8), damage +6 (u16), target +8, cause battler +9,
 * flags +10, effect +12, positions +14/+15, message +16.
 * Keep this helper exactly 0x7c bytes so the next function does not move.
 */
.section .text.salt_damage, "ax", %progbits
.global salt_cure_damage_layout_fix
salt_cure_damage_layout_fix:
    push {r4, r5, r6, r7, r8, lr}
    mov r4, r0
    mov r5, r1
    mov r6, r2
    mov r7, r3
    mov r0, r4
    mov r1, #6              /* HANDEX_DAMAGE */
    mov r2, r5
    bl BEGIN_BATTLE_EFFECT
    mov r8, r0
    mov r0, #37            /* DAMAGE_CAUSE_SICK_BIND, native indirect damage */
    strb r0, [r8, #4]
    strh r7, [r8, #6]
    strb r6, [r8, #8]
    strb r5, [r8, #9]
    mov r0, #0
    strh r0, [r8, #10]     /* no effect / hidden-target / death-suppression flags */
    add r0, r8, #16
    mov r1, #2             /* BTL_STRTYPE_SET */
    mov r2, #496           /* retail USUM Bind message, dynamic move name */
    bl SET_EFFECT_MESSAGE
    add r0, r8, #16
    mov r1, r6
    bl APPEND_EFFECT_MESSAGE_ARG             /* target */
    add r0, r8, #16
    mov r1, #864           /* Salt Cure */
    bl APPEND_EFFECT_MESSAGE_ARG
    mov r0, r4
    mov r1, r8
    bl COMMIT_BATTLE_EFFECT
    pop {r4, r5, r6, r7, r8, pc}
