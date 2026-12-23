.syntax unified
.arm
.section .text.court_filter,"ax"
/* r0=flow, r1=user, r2=side-effect ID. Match Titan's
 * Effects eligible for Court Change: 0..8, 11..14, 17 in the Gen VII enum.
 * Reject before reading state or queuing any remove/add command. */
court_change_effect_filter:
    cmp r2,#19
    bhs 1f
    ldr ip,=0x279ff
    mov ip,ip,lsr r2
    tst ip,#1
    bne COURT_SWAP_CONTINUE
1:
    mov r0,#0
    bx lr
.ltorg
