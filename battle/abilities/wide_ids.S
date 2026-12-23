/* Ability IDs use nine bits. Preserve the entire halfword from the
 * battler, command argument or factor before comparing or forwarding it. */
.macro wide site, dst, src=r0
.section .p\site,"ax"
    uxth \dst, \src
.endm

/* Ability changes, turn checks, suppression and event dispatch. */
wide 1a758, r7
wide 1a84c, r6
wide 1d3b0, r0
wide 20538, r7
wide 844f8, r6
wide 84568, r7
wide 96218, r0
wide 962c4, r0
wide b85b8, r1
wide dee04, r5
wide e2d44, r0

/* AI command argument and actual or revealed ability. */
wide 30960, r4, r2
wide 317dc, r5
wide 4bd28, r6
wide 4bd6c, r0

/* Unknown opponent. Retail reserves twelve bytes, with the three slot
 * indices at sp+0 and room for three halfwords at sp+4. Keep duplicates
 * weighted as before. If all slots are empty, retain the fallback in r6. */
.section .p4bd94,"ax"
    mov     r11, sp
    add     r10, sp, #4
    add     r4, sp, #3
1:
    ldrb    r2, [r11], #1
    mov     r1, r7
    mov     r0, r9
    bl      READ_SPECIES_ABILITY_SLOT
    cmp     r0, #0
    strhne  r0, [r10], #2
    addne   r5, r5, #1
    cmp     r11, r4
    blo     1b
    cmp     r5, #0
    beq     AI_ABILITY_RETURN
    ldr     r0, [r8, #0xe8]
    mov     r1, r5
    bl      DRAW_ABILITY_INDEX
    add     r0, sp, r0, lsl #1
    ldrh    r6, [r0, #4]
