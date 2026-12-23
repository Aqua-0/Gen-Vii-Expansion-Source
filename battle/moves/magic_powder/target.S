turn_field_move_magic_powder:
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
    mov     r10, #0
1:
    add     r0, r10, #EVAR_POKEID_TARGET1
    bl      READ_EVENT_FIELD
    mov     r11, r0                 /* target ID */
    mov     r0, r5
    mov     r1, #HANDEX_CHANGE_TYPE
    mov     r2, r8
    bl      BEGIN_BATTLE_EFFECT
    mov     r1, r0
    ldr     r0, =0x49ad             /* pure Psychic PokeTypePair */
    strh    r0, [r1, #4]
    mov     r0, #0
    strb    r11, [r1, #7]
    strb    r0, [r1, #6]
    strb    r0, [r1, #8]
    mov r0,#1
    strb r0,[r1,#9]
    mov     r0, r5
    bl      COMMIT_BATTLE_EFFECT
    add     r10, r10, #1
    cmp     r10, r9
    blo     1b
    b       finish_field_move_event

.ltorg
