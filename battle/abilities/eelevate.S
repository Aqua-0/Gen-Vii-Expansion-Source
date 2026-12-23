/* The airborne check and knockout reward share a factor. Only a knockout
 * credited to the holder raises its highest stat.
 */
expanded_ability_eelevate:
    cmp     r6, #REM_EVENT_CHECK_FLYING
    beq     1f
    cmp     r6, #REM_EVENT_DAMAGEPROC_END_HIT_REAL
    bne     finish_ability_event
    bl      expanded_ability_owner_scored_ko
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    bl      expanded_ability_highest_stat
    mov     r3, r0
    mov     r0, r5
    mov     r1, r8
    mov     r2, r8
    bl      queue_stat_change
    b       finish_ability_event
1:
    mov     r0, #REM_EVAR_POKEID
    bl      READ_EVENT_FIELD
    cmp     r0, r8
    bne     finish_ability_event
    mov     r0, #REM_EVAR_GEN_FLAG
    mov     r1, #1
    bl      WRITE_EVENT_FIELD
    b       finish_ability_event
