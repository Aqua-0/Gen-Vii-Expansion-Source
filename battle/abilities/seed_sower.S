/* Queue Grassy Terrain only after the holder takes a hit. The shared predicate
 * filters self-hits and Substitute damage.
 */
expanded_ability_seed_sower:
    cmp     r6, #REM_EVENT_WAZA_DMG_REACTION
    bne     finish_ability_event
    bl      expanded_ability_real_hit_on_owner
    cmp     r0, #0
    beq     finish_ability_event
    mov     r0, r5
    mov     r1, r8
    mov     r2, #REM_GROUND_GRASS
    bl      queue_terrain_change
    b       finish_ability_event
