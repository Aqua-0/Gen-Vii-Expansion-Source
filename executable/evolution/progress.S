.syntax unified
.arm

.section .step_site, "ax"
    b       field_step

.text
/* FieldRo updates the egg step clock once per step, even without an
 * Egg. Only this caller resumes by moving the party from r8 to r0. */
field_step:
    str     r1, [r0, #116]
    tst     lr, #3
    bxne    lr
    ldr     r2, [lr]
    ldr     r3, =0xe1a00008
    cmp     r2, r3
    bxne    lr
    ldrb    r2, [r8, #24]
    cmp     r2, #0
    bxeq    lr
    push    {r4, lr}
    ldr     r4, [r8]
    mov     r0, r4
    bl      species
    sub     r0, r0, #920
    cmp     r0, #2              @ Pawmo
    cmpne   r0, #26             @ Bramblin
    cmpne   r0, #33             @ Rellor
    bne     done
    mov     r0, r4
    mov     r1, #2
    bl      is_egg
    cmp     r0, #0
    bne     done
    mov     r0, r4
    mov     r1, #1
    bl      progress
done:
    pop     {r4, pc}

/* The low half of FormArgument is unused by these species. Open and
 * close the record through the game so boxed Pokémon retain progress. */
.global progress
progress:
    push    {r4-r6, lr}
    ldr     r4, [r0, #12]
    mov     r5, r1
    mov     r0, r4
    bl      open_record
    mov     r0, r4
    mov     r1, #1
    bl      block_a
    ldrh    r6, [r0, #52]
    cmp     r5, #0
    beq     finish
    movmi   r6, #0
    bmi     save
    cmp     r6, #1000
    bhs     finish
    add     r6, r6, r5
save:
    strh    r6, [r0, #52]
finish:
    mov     r0, r4
    bl      close_record
    mov     r0, r6
    pop     {r4-r6, pc}

.section .condition, "ax"
    /* Method 52 has already been handled by the rare form check. */
    sub     r2, r1, #50
    cmp     r2, #5
    bhi     check_damage
    mov     r0, r6
    mov     r1, #0
    bl      progress
    ldrh    r1, [r4, #2]
    cmp     r0, r1
    blo     level_failed
    ldrb    r1, [r4]
    cmp     r1, #54
    beq     male_route
    bhi     female_route
    b       level_passed

.section .cleanup, "ax"
    sub     r0, r6, #50
    cmp     r0, #5
    bhi     return_flags
    cmp     r6, #52
    beq     return_flags
    push    {r3, lr}
    mov     r0, r4
    mvn     r1, #0
    bl      progress
    pop     {r3, lr}
return_flags:
    cmp     r6, #6
    bx      lr

.section .pp_site, "ax"
    b       spend_pp

/* Battle's PP deduction command tail-calls the party setter. Match
 * its call instruction so healing and ordinary PP writes do not count.
 * Pressure still represents just one use. */
.section .move_use, "ax"
spend_pp:
    push    {r4-r8, lr}
    tst     lr, #3
    bne     set_pp
    ldr     r3, [lr, #-4]
    ldr     r12, =battle_pp_call
    cmp     r3, r12
    bne     set_pp
    push    {r0-r3}
    bl      species
    cmp     r0, #57
    ldreq   r4, =889            @ Primeape, Rage Fist
    beq     check_slot
    cmp     r0, #234
    bne     restore
    ldr     r4, =828            @ Stantler, Psyshield Bash
check_slot:
    ldm     sp, {r0, r1}
    bl      read_move
    cmp     r0, r4
    bne     restore
    ldr     r0, [sp]
    mov     r1, #1
    bl      progress
restore:
    pop     {r0-r3}
set_pp:
    b       resume_pp

/* Check current damage at level-up. Healing removes that damage. */
check_damage:
    cmp     r1, #49
    bne     level_failed
    mov     r0, r6
    bl      current_hp
    cmp     r0, #0
    beq     level_failed
    mov     r5, r0
    mov     r0, r6
    bl      max_hp
    sub     r0, r0, r5
    ldrh    r1, [r4, #2]
    cmp     r0, r1
    bge     level_passed
    b       level_failed

.section .return_site, "ax"
    bl      battle_level
    nop

/* Return the comparison flags used to schedule the field evolution
 * check. Only a qualifying Galarian Farfetch'd can skip leveling up. */
.section .battle_level, "ax"
battle_level:
    push    {r4, lr}
    mov     r4, r0
    bl      read_level
    cmp     r6, r0
    poplo   {r4, pc}
    mov     r0, r4
    bl      species
    cmp     r0, #83
    bne     no_extra_check
    mov     r0, r4
    bl      read_form
    cmp     r0, #1
    bne     no_extra_check
    mov     r0, r4
    mov     r1, #0
    bl      progress
    rsbs    r0, r0, #2          @ Carry clear once three hits are recorded
    pop     {r4, pc}
no_extra_check:
    cmp     r0, r0
    pop     {r4, pc}
