/* Damage-root routing runs AFTER immunity, Protect and accuracy filtering.
 * Dragon Darts uses the enemy-all target set: with two eligible targets use
 * the native one-hit-per-target path; with one survivor use native two-hit.
 * Ordinary multi-hit/spread attacks keep their retail routing and ratios. */
turn_darts_count:
    ldrh ip,[r5]
    ldr r0,=751
    cmp ip,r0
    ldrbeq r0,[r11,#0x2c]
    beq BATTLE_TARGET_01FDDC
    mov r0,r11
    b BATTLE_TARGET_01FDD8
turn_darts_ratio:
    ldrh ip,[r10]
    ldr r0,=751
    cmp ip,r0
    moveq r8,#0x1000
    beq BATTLE_TARGET_025270
    mov r0,r3
    b BATTLE_TARGET_02524C
// Synchronize the queued visual defender with the filtered damage recipients.
// r6=battle state, r5=WAZAPARAM, r11=PokeSet, before damage dispatch.
turn_darts_visual_defender:
    push {r0-r3,ip,lr}
    ldrh r0,[r5]
    ldr ip,=751
    cmp r0,ip
    bne 2f
    mov r0,#4
    ldrb r1,[r11,#0x2c]
    cmp r1,#1
    bne 1f
    mov r0,r11
    mov r1,#0
    bl BATTLE_TARGET_0844C0
    cmp r0,#0
    moveq r0,#4
    beq 1f
    ldrb r1,[r0,#0x19]
    add r0,r6,#0x1000
    add r0,r0,#0x60
    bl BATTLE_TARGET_088F04
1:
    ldr r1,[r6,#0xdbc]
    strb r0,[r1,#3]
2:
    pop {r0-r3,ip,lr}
    mov r0,r11
    b BATTLE_TARGET_01FDA4

// Move effect playback: presentation range only; move data remains single-target.
// A NULL defender means both opponents, otherwise use the explicit defender.
turn_darts_visual_range:
    ldrb r0,[r4,#0x25c]
    push {r1,ip}
    add r1,r4,#0x200
    ldrh r1,[r1,#0x5a]
    ldr ip,=751
    cmp r1,ip
    bne 1f
    ldrb r1,[r4,#0x259]
    cmp r1,#4
    moveq r0,#5
    movne r0,#0
1:
    pop {r1,ip}
    b BATTLE_TARGET_038F74
