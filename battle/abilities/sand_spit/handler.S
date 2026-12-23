/* Build the weather command in the hit callback and commit it through the
 * battle effect queue.
 */
.section .text.entry_ability_sand_spit, "ax", %progbits
.global entry_ability_sand_spit_handler
.type entry_ability_sand_spit_handler, %function
entry_ability_sand_spit_handler:
    ldrh    ip, [r0, #0x38]
    cmp     ip, #245
    bne     donor_water_compaction_steam_engine

    push    {r4, r5, r6, lr}
    mov     r4, r1
    mov     r5, r2

    mov     r0, #EVAR_POKEID_DEF
    bl      READ_EVENT_FIELD
    cmp     r0, r5
    bne     9f
    mov     r0, #EVAR_MIGAWARI_FLAG
    bl      READ_EVENT_FIELD
    cmp     r0, #0
    bne     9f

    mov     r0, r4
    mov     r1, #HANDEX_CHANGE_WEATHER
    mov     r2, r5
    bl      BEGIN_BATTLE_EFFECT
    mov     r6, r0
    ldr     r0, [r6]
    orr     r0, r0, #0x800000
    str     r0, [r6]
    mov     r0, #BTL_WEATHER_SAND
    strb    r0, [r6, #4]
    mov     r0, #BTL_WEATHER_TURN_DEFAULT
    strb    r0, [r6, #5]
    mov     r0, #0
    strb    r0, [r6, #6]
    strb    r0, [r6, #7]
    mov     r0, r4
    mov     r1, r6
    bl      COMMIT_BATTLE_EFFECT
9:
    pop     {r4, r5, r6, pc}
.size entry_ability_sand_spit_handler, . - entry_ability_sand_spit_handler
