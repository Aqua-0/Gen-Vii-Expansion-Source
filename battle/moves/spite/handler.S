.section .text.terrain_spite_cap, "ax", %progbits
.global terrain_spite_pp_cap
.type terrain_spite_pp_cap, %function
terrain_spite_pp_cap:
    /*
     * GetKeyTiming The retail timing lookup Spite caps its decrement at four.  Eerie Spell uses the same
     * validated PP path but caps at three; ordinary Spite remains unchanged.
     */
    push    {r0, r1, r2, r3, lr}
    sub     sp, sp, #4
    mov     r0, #EVAR_WAZAID
    bl      READ_EVENT_FIELD
    mov     ip, #4
    ldr     r1, =826
    cmp     r0, r1
    moveq   ip, #3
    add     sp, sp, #4
    pop     {r0, r1, r2, r3, lr}
    cmp     r5, ip
    movhi   r5, ip
    b       SPITE_CAP_CONTINUE
    .ltorg
.size terrain_spite_pp_cap, . - terrain_spite_pp_cap
