.section .text.unified_messages,"ax"
.arm

.equ MSG_salt, 1950

.equ MSG_revive, 1954

.equ MSG_doodle, 1958

.equ MSG_corrode, 1968

.equ MSG_court, 1978

.equ MSG_shock, 1982

.equ MSG_tar, 1986

.equ MSG_retreat, 1990

.equ MSG_octolock, 1994

.equ MSG_poltergeist, 1998

.equ MSG_tea, 65911

.equ MSG_tidy, 65912

.equ MSG_cheer, 2002

.equ MSG_toxic_spikes, 65913

.equ MSG_costar, 2006

.equ MSG_aroma, 2010

.equ MSG_wandering, 2014

.equ MSG_fetch, 2018

.equ MSG_proto_sun, 2022

.equ MSG_proto_item, 2026

.equ MSG_quark_terrain, 2030

.equ MSG_quark_item, 2034

.equ MSG_proto_end, 2038

.equ MSG_quark_end, 2042

.equ MSG_up_atk, 2046

.equ MSG_up_def, 2050

.equ MSG_up_spatk, 2054

.equ MSG_up_spdef, 2058

.equ MSG_up_speed, 2062


/* r0=str param,r1=encoded message ID,r2/r3/ip=args 0/1/2. */
unified_init_message:
 push {r4,r5,r6,r7,r8,lr}
 mov r4,r0
 mov r5,r1
 mov r6,r2
 mov r7,r3
 mov r8,ip
 mov r1,#2
 tst r5,#0x10000
 movne r1,#1
 bic r2,r5,#0x10000
 bl SET_EFFECT_MESSAGE
 mov r0,r4
 mov r1,r6
 bl APPEND_EFFECT_MESSAGE_ARG
 mov r0,r4
 mov r1,r7
 bl APPEND_EFFECT_MESSAGE_ARG
 mov r0,r4
 mov r1,r8
 bl APPEND_EFFECT_MESSAGE_ARG
 pop {r4,r5,r6,r7,r8,pc}
/* Same args but r0=flow. Success variant follows a queued effect command. */
unified_queue_success:
 push {r4,r5,r6,r7,r8,r9,r10,lr}
 mov r9,#0x1000000
 b 1f
unified_queue_message:
 push {r4,r5,r6,r7,r8,r9,r10,lr}
 mov r9,#0
1:
 mov r4,r0
 mov r5,r1
 mov r6,r2
 mov r7,r3
 mov r8,ip
 mov r1,#3
 bl BEGIN_BATTLE_EFFECT
 mov r10,r0
 ldr r1,[r0]
 orr r1,r1,r9
 str r1,[r0]
 add r0,r10,#4
 mov r1,r5
 mov r2,r6
 mov r3,r7
 mov ip,r8
 bl unified_init_message
 mov r0,r4
 mov r1,r10
 bl COMMIT_BATTLE_EFFECT
 pop {r4,r5,r6,r7,r8,r9,r10,pc}
