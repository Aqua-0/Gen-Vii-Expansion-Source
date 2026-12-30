.section .substitute_notice,"ax"
    bl      substitute_notice
.section .binding_notice,"ax"
    bl      binding_notice

.section .text.battle_notices,"ax"
holder_notice:
    mov     r0, r5
    mov     r2, r8
    mov     r3, r7
    mov     ip, #0
    b       unified_queue_message

gold_immunity_notice:
    push    {r4, lr}
    mov     r1, #280
    bl      holder_notice
    mov     r0, r5
    pop     {r4, pc}

blocked_change_notice:
    cmp     r7, #528
    streq   r0, [r4, #0x1c]
    beq     finish_ability_event
    cmp     r0, #0
    beq     finish_ability_event
    ldr     r1, =2152              @ Ability Shield
    bl      holder_notice
    b       finish_ability_event

/* Stat checks can run twice. Announce the confirmed failure once per move. */
clear_amulet_event:
    cmp     r6, #115               @ stat change failed
    bne     clear_amulet
    bl      event_battler_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
    ldr     r0, [r4, #0x1c]
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #0
    str     r0, [r4, #0x1c]
    mov     r0, #29                @ move serial, zero for other effects
    bl      READ_EVENT_FIELD
    ldr     r1, [r4, #0x20]
    cmp     r0, #0
    beq     2f
    cmp     r0, r1
    beq     finish_ability_event
2:
    str     r0, [r4, #0x20]
    ldr     r1, =2156
    bl      holder_notice
    b       finish_ability_event

stat_item_notice:
    push    {r4, lr}
    ldr     r1, =531               @ Mirror Herb
    cmp     r7, r1
    ldreq   r1, =2160
    bleq    holder_notice
    ldr     r3, [r4, #0x1c]
    pop     {r4, pc}

chilly_reception_notice:
    push    {r4, lr}
    mov     r0, #EVAR_POKEID_ATK
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    popne   {r4, pc}
    ldr     r1, =2136
    bl      holder_notice
    pop     {r4, lr}
    b       field_move_push_hail

charge_move_notice:
    cmp     r6, #EVENT_TAME_START
    bne     field_move_allow
    mov     r0, #EVAR_POKEID_ATK
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_field_move_event
    cmp     r7, #800
    ldreq   r1, =2140              @ Meteor Beam
    ldrne   r1, =2144              @ Electro Shot
    bl      holder_notice
    b       finish_field_move_event

/* The substitute builder saves its caller at sp+36. Only replace the
 * standard line when returning to Shed Tail. */
substitute_notice:
    ldr     r2, [sp, #36]
    adr     r1, 1f
    sub     r2, r2, r1
    ldr     r1, 1f
    cmp     r2, r1
    ldreq   r2, =2132
    ldrne   r2, =1050
    bx      lr
1:  .word   shed_tail_substitute_return - .

/* Rejoin the binding callback at its common message setup for Snap Trap. */
binding_notice:
    ldr     r1, =779
    cmp     r0, r1
    ldreq   r2, =2148
    addeq   pc, lr, #0x68
    cmp     r0, #250
    bx      lr
.ltorg
