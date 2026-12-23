/* The throw result arrives in r4. Only a failed throw enters the factor scan,
 * with the original ball item still in r10.
 */
record_failed_ball_throw:
    cmp r4,#0
    bne BATTLE_TARGET_02E1E4
    push {r0-r3,r6-r8,lr}
    ldr r0,[sp,#68]
    ldrb r7,[r0,#25]
    bl PATCH_EXPANDED_ABILITY_GET_FACTOR_HEAD
    mov r6,r0
fetch_loop:
    cmp r6,#0
    beq fetch_end
    ldrb r0,[r6,#16]
    cmp r0,#4
    ldrheq r0,[r6,#56]
    cmpeq r0,#237
    ldrbeq r0,[r6,#58]
    cmpeq r0,r7
    beq fetch_found
    ldr r6,[r6,#4]
    b fetch_loop
fetch_found:
    ldr r0,[r6,#28]
    cmp r0,#0
    bne fetch_end
    mov r0,r5
    mov r1,r7
    bl LOOK_UP_BATTLER
    ldrh r1,[r0,#18]
    cmp r1,#0
    streq r10,[r6,#32]
fetch_end:
    pop {r0-r3,r6-r8,lr}
    cmp r4,#0
    b BATTLE_TARGET_02E1E4
