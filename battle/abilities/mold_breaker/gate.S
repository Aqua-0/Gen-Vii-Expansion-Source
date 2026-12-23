/* Only ability factors use the stacked ability ID. IDs 319 and 283 take the
 * skip path immediately.
 */
turn_expanded_ability_mold_breaker_skip_entry:
    cmp     r2, #REM_FACTOR_ABILITY
    bne     1f
    ldr     ip, [sp]               
    sub     ip, ip, #256
    cmp ip,#63
    moveq r0,#1
    bxeq lr
    cmp     ip, #27                
    moveq   r0, #1
    bxeq    lr
1:
    push    {r4, lr}               
    cmp     r2, #REM_FACTOR_ABILITY
    b       REM_MOLD_BREAKER_SKIP_CONTINUE




.ltorg
