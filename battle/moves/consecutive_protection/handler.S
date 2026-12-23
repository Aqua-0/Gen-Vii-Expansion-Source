/* Treat IDs 792, 852 and 908 as protection moves. Reconstruct the retail table
 * pointer for all other IDs.
 */
turn_protect_previous:
    ldr ip,=792
    cmp r0,ip
    ldrne ip,=852
    cmpne r0,ip
    ldrne ip,=908
    cmpne r0,ip
    beq BATTLE_TARGET_0CD26C
    adr r2,turn_protect_pool_ref
    ldr ip,turn_protect_pool_delta
    add r2,r2,ip
    ldr r2,[r2]
    b BATTLE_TARGET_0CD200
turn_protect_pool_ref:
    nop
turn_protect_pool_delta:
    .word turn_native_protect_pool-turn_protect_pool_ref
