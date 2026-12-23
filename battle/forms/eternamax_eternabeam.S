.syntax unified
.arch armv6k
.arm
.text
.global eternabeam_surface
.global eternabeam_setup
.global eternabeam_action
.global eternabeam_animation
/* Only the battle surface changes; truth move and all PP/link fields survive. */
eternabeam_surface:
 ldr r1,=744
 mov r2,r1
 ldrh r3,[r0,#0xc]
 ldr ip,=890
 cmp r3,ip
 bne slots
 ldrb r3,[r0,#0x239]
 cmp r3,#1
 moveq r2,#768
 addeq r2,r2,#27
slots:
 add r0,r0,#0x1fc
 mov r3,#4
slot:
 ldrh ip,[r0]
 cmp ip,r1
 bne next
 cmp r2,r1
 bne write
 ldrh ip,[r0,#6]
 sub ip,ip,#768
 cmp ip,#27
 bne next
write:
 strh r2,[r0,#6]
next:
 add r0,r0,#14
 subs r3,r3,#1
 bne slot
 bx lr
/* Chain the existing Zygarde setup helper, which owns the stock epilogue. */
eternabeam_setup:
 mov r0,r4
 bl eternabeam_surface
 b PATCH_ZYGARDE_NIHIL_SETUP_RETURN
/* Transform precedes fight processing, including on the activation turn. */
eternabeam_action:
 push {r4,lr}
 ldrh r0,[r6,#0xc]
 ldr r1,=890
 cmp r0,r1
 bne action_done
 ldrb r0,[r6,#0x239]
 cmp r0,#1
 bne action_done
 mov r0,r6
 bl eternabeam_surface
 ldr r0,[r9]
 mov r1,r0,lsr #8
 uxth r1,r1
 ldr r2,=744
 cmp r1,r2
 bne action_done
 ldr r1,=0xff0000ff
 and r0,r0,r1
 mov r1,#768
 add r1,r1,#27
 orr r0,r0,r1,lsl #8
 str r0,[r9]
action_done:
 pop {r4,lr}
 b PATCH_ZYGARDE_NIHIL_FIGHT_ACTION
eternabeam_animation:
 cmp r2,#0
 bne anim_fallback
 ldr ip,=795
 cmp r1,ip
 ldreq r0,=1248
 bxeq lr
anim_fallback:
 b PATCH_NIHIL_LIGHT_SELECTOR
.ltorg
