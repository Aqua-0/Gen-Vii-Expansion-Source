/* Read the user's current form during parameter lookup and write the
 * corresponding move type.
 */
effect_ivy_cudgel:
    cmp     r6, #FINAL_EVENT_WAZA_PARAM
    bne     finish_move_event
    bl      event_battler_is_move_user
    cmp     r0, #0
    beq     finish_move_event
    mov     r0, r5
    mov     r1, r8
    bl      LOOK_UP_BATTLER
    ldrh    r1, [r0, #FINAL_BPP_SPECIES]
    ldr     ip, =1017
    cmp     r1, ip
    bne     finish_move_event
    ldrb    r0, [r0, #FINAL_BPP_FORM]
    cmp     r0, #1
    moveq   r1, #FINAL_TYPE_WATER
    cmp     r0, #2
    moveq   r1, #FINAL_TYPE_FIRE
    cmp     r0, #3
    moveq   r1, #FINAL_TYPE_ROCK
    cmp     r0, #1
    movlo   r1, #FINAL_TYPE_GRASS
    mov     r0, #FINAL_EVAR_WAZA_TYPE
    bl      WRITE_EVENT_FIELD
    b       finish_move_event
