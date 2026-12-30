/* Skip only the four damaging or hindering side effects on entry. */
hazard_entry:
    cmp     r6, #REM_EVENT_MEMBER_IN
    bne     delegate_to_move_dispatch
    sub     r0, r7, #6
    cmp     r0, #2
    bls     1f
    cmp     r7, #14
    bne     delegate_to_move_dispatch
1:
    mov     r0, #REM_EVAR_POKEID
    bl      READ_EVENT_FIELD
    bl      active_item
    sub     r1, r1, #520
    cmp     r1, #2
    beq     finish_ability_event
    b       delegate_to_move_dispatch

/* The damage calculator keeps the defender at sp+0x14. Suppress only
 * the sun/rain multiplier, leaving the field weather intact. */
defender_weather:
    push    {r4, lr}
    ldrb    r1, [r8, #FINAL_BPP_ID]   @ attacker in the damage calculator
    bl      move_weather
    mov     r4, r0
    bl      IS_SUNLIGHT
    cmp     r0, #0
    moveq   r0, r4
    bleq    IS_RAIN
    cmp     r0, #0
    beq     1f
    ldr     r0, [sp, #0x1c]
    ldrb    r0, [r0, #FINAL_BPP_ID]
    bl      active_item
    sub     r1, r1, #520
    cmp     r1, #7
    moveq   r4, #0
1:
    mov     r0, r4
    pop     {r4, pc}

gas_against_holder:
    push    {r4, lr}
    bl      expanded_ability_neutralizing_gas_active
    cmp     r0, #0
    popeq   {r4, pc}
    ldrb    r0, [r4, #0x3a]
    bl      active_item
    sub     r1, r1, #884
    cmp     r1, #2
    moveq   r0, #0
    movne   r0, #1
    pop     {r4, pc}

ability_shield:
    cmp     r6, #REM_EVENT_ADDSICK_CHECKFAIL
    bne     1f
    mov     r0, #REM_EVAR_SICKID
    bl      READ_EVENT_FIELD
    cmp     r0, #16                 @ Gastro Acid
    bne     finish_ability_event
    mov     r0, #REM_EVAR_DEF
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    beq     deny_change
    b       finish_ability_event
1:
    cmp     r6, #209
    bne     finish_ability_event
    bl      event_battler_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
    b       deny_change

clear_amulet:
    cmp     r6, #REM_EVENT_RANKEFF_LAST_CHECK
    bne     finish_ability_event
    bl      event_battler_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #REM_EVAR_ATK
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    beq     finish_ability_event
    mov     r0, #REM_EVAR_VOLUME
    bl      READ_EVENT_FIELD
    cmp     r0, #0
    bge     finish_ability_event
deny_change:
    mov     r0, #REM_EVAR_FAIL
    mov     r1, #1
    bl      WRITE_EVENT_FIELD
    b       blocked_change_notice

/* Use the retail Shield Dust callbacks with the item as their factor. */
.macro callback event, target
    cmp     r6, #\event
    bne     1f
    mov     r0, r4
    mov     r1, r5
    mov     r2, r8
    add     r3, r4, #0x1c
    bl      \target
    b       finish_ability_event
1:
.endm
covert_cloak:
    callback 123, cloak_status
    callback 103, cloak_damage
    callback 132, cloak_effect
    callback 95, cloak_reaction
    callback 157, cloak_hit
    b       finish_ability_event

punching_glove:
    cmp     r6, #45
    beq     1f
    cmp     r6, #REM_EVENT_WAZA_POWER
    bne     finish_ability_event
    bl      attacker_is_ability_holder
    b       2f
1:
    bl      event_battler_is_ability_holder
2:
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #REM_EVAR_WAZAID
    bl      READ_EVENT_FIELD
    mov     r1, #7
    bl      CHECK_MOVE_FLAG
    cmp     r0, #0
    beq     finish_ability_event
    cmp     r6, #45
    beq     3f
    mov     r0, #53
    ldr     r1, =4506
    bl      SCALE_EVENT_FIELD
    b       finish_ability_event
3:
    mov     r0, #REM_EVAR_CONTACT
    mov     r1, #0
    bl      WRITE_EVENT_FIELD
    b       finish_ability_event
    .ltorg

loaded_dice:
    cmp     r6, #FINAL_EVENT_HIT_COUNT
    bne     finish_ability_event
    bl      attacker_is_ability_holder
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, #REM_EVAR_WAZAID
    bl      READ_EVENT_FIELD
    cmp     r0, #860               @ Population Bomb
    beq     1f
    cmp     r0, #167               @ Triple Kick
    sub     r1, r0, #812
    cmpne   r1, #1                 @ Triple Axel
    beq     2f
    mov     r0, #FINAL_EVAR_HIT_MAX
    bl      READ_EVENT_FIELD
    cmp     r0, #5
    bne     finish_ability_event
    mov     r0, #FINAL_EVAR_HIT_CURRENT
    bl      READ_EVENT_FIELD
    cmp     r0, #4
    bhs     finish_ability_event
    mov     r0, #2
    b       3f
1:
    mov     r0, #7
3:
    bl      ROLL_BELOW
    add     r1, r0, #4
    mov     r0, #FINAL_EVAR_HIT_CURRENT
    bl      WRITE_EVENT_FIELD
    b       finish_ability_event
2:
    mov     r0, #REM_EVAR_GEN_FLAG
    mov     r1, #1
    bl      WRITE_EVENT_FIELD
    b       finish_ability_event
