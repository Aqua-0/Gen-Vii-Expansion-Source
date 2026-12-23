/* Build the cure effect during move execution. The attacker check keeps other
 * factors from submitting duplicate commands.
 */
field_move_jungle_healing:
    cmp     r6, #EVENT_UNCATEGORIZE_WAZA
    bne     finish_field_move_event
    mov     r0, #EVAR_POKEID_ATK
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_field_move_event
    mov     r0, #EVAR_TARGET_POKECNT
    bl      READ_EVENT_FIELD
    movs    r9, r0
    beq     finish_field_move_event
    mov     r0, r5
    mov     r1, #HANDEX_CURE_SICK
    mov     r2, r8
    bl      BEGIN_BATTLE_EFFECT
    mov     r11, r0
    mov     r0, #WAZASICK_EX_POKEFULL
    strb    r0, [r11, #4]
    strb    r9, [r11, #17]
    mov     r10, #0
1:
    add     r0, r10, #EVAR_POKEID_TARGET1
    bl      READ_EVENT_FIELD
    add     r1, r11, r10
    strb    r0, [r1, #5]
    add     r10, r10, #1
    cmp     r10, r9
    blo     1b
    mov     r0, r5
    mov     r1, r11
    bl      COMMIT_BATTLE_EFFECT
    b       finish_field_move_event
