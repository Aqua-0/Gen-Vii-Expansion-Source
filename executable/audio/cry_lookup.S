    .syntax unified
    .arm
    .text
    .global full_cry_lookup_cave
    .global full_cry_lookup_table

/*
 * Form-aware Pokémon-cry lookup.
 *
 * The cry hook branches to SELECT_FORM_CRY
 * before the retail species/form voice table is indexed.
 *
 * Inputs at the hook:
 *   r4 = species
 *   r5 = VoiceType (0..3)
 *   r6 = local form
 *
 * The appended voice archive has one shared CSEQ at member 5333 and 288
 * one-wave CWARs beginning at member 5334.  Base clips occupy indices
 * species-808 (0..217).  Form slots span 218..287, with 285 unmapped.
 *
 * A generated sorted table is appended immediately at
 * full_cry_lookup_table.  Each record is:
 *
 *   u16 key       = species | (form << 11)
 *   u16 clip      = 0..287, or 0x8000 for base-cry fallback
 *
 * The table ends with key 0xffff.  Known stock-species fallback forms force
 * r6 to zero before returning to the retail path, preventing a post-Gen-7
 * form number from indexing beyond the stock form rows.
 */


full_cry_lookup_cave:
    cmp     r6, #0
    beq     base_check
    cmp     r6, #31
    bhi     base_check
    cmp     r4, #2048
    bhs     stock_replay

    orr     r0, r4, r6, lsl #11
    adr     r1, full_cry_lookup_table
1:
    ldr     r2, [r1], #4
    uxth    r3, r2
    cmp     r3, r0
    blo     1b
    bne     base_check

    mov     r2, r2, lsr #16
    tst     r2, #0x8000
    beq     route_clip

    /* A known fallback form uses its expansion or stock base cry. */
    sub     r2, r4, #808
    cmp     r2, #217
    bls     route_clip
    mov     r6, #0
    b       stock_replay

base_check:
    sub     r2, r4, #808
    cmp     r2, #217
    bls     route_clip

stock_replay:
    cmp     r4, #0
    b       VOICE_REPLAY

route_clip:
    ldr     r3, base_voice_id
    add     r5, r3, r2, lsl #16
    b       VOICE_CONTINUE

    .balign 4
base_voice_id:
    /* high u16 = first appended CWAR, low u16 = shared CSEQ. */
    .word   0x14d614d5

full_cry_lookup_table:
    /* Generated {u16 key, u16 clip} records are appended by the builder. */
