/* Expand occupied positions into battler IDs before building the stat reset
 * command.
 */
entry_ability_curious_medicine:
    push    {r4, r5, r6, r7, r8, r9, r10, r11, lr}
    sub     sp, sp, #20
    mov     r4, r1
    mov     r5, r2
    mov     r0, #EVAR_POKEID
    bl      READ_EVENT_FIELD
    cmp     r0, r5
    bne     8f

    mov     r0, r4
    mov     r1, r5
    bl      FIND_OCCUPIED_POSITION
    orr     r1, r0, #(BTL_EXPOS_AREA_FRIENDS << 8)
    mov     r0, r4
    mov     r2, sp
    bl      EXPAND_BATTLER_IDS
    movs    r6, r0
    beq     8f

    mov     r0, r4
    mov     r1, #HANDEX_TOKWIN_IN
    mov     r2, r5
    bl      RUN_BATTLE_EFFECT

    mov     r0, r4
    mov     r1, #HANDEX_RESET_RANK
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r8, r0
    strb    r6, [r8, #4]
    mov     r7, #0
3:
    ldrb    r0, [sp, r7]
    add     r1, r8, r7
    strb    r0, [r1, #5]
    add     r7, r7, #1
    cmp     r7, r6
    blo     3b
    mov     r0, r4
    mov     r1, r8
    bl      COMMIT_BATTLE_EFFECT

    mov     r0, r4
    mov     r1, #HANDEX_TOKWIN_OUT
    mov     r2, r5
    bl      RUN_BATTLE_EFFECT
8:
    add     sp, sp, #20
    pop     {r4, r5, r6, r7, r8, r9, r10, r11, pc}
    .ltorg
.size entry_ability_entry_handler, . - entry_ability_entry_handler
