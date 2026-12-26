.syntax unified
.arm

/* Bag.cro calls through this table in the resident executable. */
.text
    b       set_ability_slot
    b       read_ability_slot
    b       set_effort
    b       write_mint

/* Called with the party record already open. Block C bytes 0x9e..9f
 * store a tagged stat nature. Keep the original nature in block A. */
write_mint:
    push    {r4-r6, lr}
    mov     r4, r0
    mov     r5, r1
    ldr     r0, [r4, #12]
    mov     r1, #0
    bl      record_c
    orr     r5, r5, #0x4d00
    strh    r5, [r0, #0x26]
    mov     r0, r4
    bl      refresh_atk
    mov     r0, r4
    bl      refresh_def
    mov     r0, r4
    bl      refresh_spa
    mov     r0, r4
    bl      refresh_spd
    mov     r0, r4
    pop     {r4-r6, lr}
    b       refresh_spe

stat_nature:
    push    {r4-r6, lr}
    mov     r5, r0
    bl      open_record
    mov     r0, r5
    mov     r1, #0
    bl      record_c
    ldrh    r4, [r0, #0x26]
    sub     r4, r4, #0x4d00
    cmp     r4, #25
    blo     1f
    mov     r0, r5
    mov     r1, #0
    bl      record_block
    ldrb    r4, [r0, #0x14]
1:
    mov     r0, r5
    bl      close_record
    mov     r0, r4
    pop     {r4-r6, pc}

.macro stat_site name
.section .\name,"ax"
    bl      stat_nature
.endm
stat_site speed
stat_site attack
stat_site defense
stat_site sp_attack
stat_site sp_defense
stat_site nature_modifier
stat_site read_attack
stat_site read_defense
stat_site read_sp_attack
stat_site read_sp_defense
stat_site read_speed
