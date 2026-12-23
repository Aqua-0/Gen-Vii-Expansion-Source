damage_move_super_effective_power:
    /*
     * Use the same post-affinity ratio stage as Solid Rock and Filter.
     * BTL_TYPEAFF_1 is 7; larger encodings are super effective.
     */
    cmp     r6, #EVENT_WAZA_DMG_PROC2
    bne     finish_damage_move_event
    mov     r0, #EVAR_POKEID_ATK
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_damage_move_event
    mov     r0, #EVAR_TYPEAFF
    bl      READ_EVENT_FIELD
    cmp     r0, #7
    bls     finish_damage_move_event
    mov     r0, #EVAR_RATIO
    ldr     r1, =0x1555             /* floor(4096 * 4 / 3) */
    bl      SCALE_EVENT_FIELD
    b       finish_damage_move_event
