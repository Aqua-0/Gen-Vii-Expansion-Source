/* Resolve occupied positions to battlers and check their status before adding
 * recipients to the cure effect.
 */
entry_ability_pastel_veil_entry:
    push    {r4, r5, r6, r7, r8, r9, r10, r11, lr}
    sub     sp, sp, #20
    mov     r4, r1
    mov     r5, r2
    mov     r0, #EVAR_POKEID
    bl      READ_EVENT_FIELD
    cmp     r0, r5
    bne     8f

    strb    r5, [sp]
    mov     r0, r4
    mov     r1, r5
    bl      FIND_OCCUPIED_POSITION
    orr     r1, r0, #(BTL_EXPOS_AREA_FRIENDS << 8)
    mov     r0, r4
    add     r2, sp, #1
    bl      EXPAND_BATTLER_IDS
    add     r6, r0, #1

    mov     r7, #0
    mov     r8, #0
1:
    ldrb    r1, [sp, r7]
    mov     r0, r4
    bl      LOOK_UP_BATTLER
    mov     r1, #WAZASICK_DOKU
    bl      CHECK_BATTLER_STATUS
    cmp     r0, #0
    movne   r8, #1
    add     r7, r7, #1
    cmp     r7, r6
    blo     1b
    cmp     r8, #0
    beq     8f

    mov     r0, r4
    mov     r1, #HANDEX_CURE_SICK
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r8, r0
    ldr     r0, [r8]
    orr     r0, r0, #0x800000
    str     r0, [r8]
    mov     r0, #WAZASICK_DOKU
    strb    r0, [r8, #4]
    strb    r6, [r8, #17]
    mov     r7, #0
2:
    ldrb    r0, [sp, r7]
    add     r1, r8, r7
    strb    r0, [r1, #5]
    add     r7, r7, #1
    cmp     r7, r6
    blo     2b
    mov     r0, r4
    mov     r1, r8
    bl      COMMIT_BATTLE_EFFECT
8:
    add     sp, sp, #20
    pop     {r4, r5, r6, r7, r8, r9, r10, r11, pc}
