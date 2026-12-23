.syntax unified
.arm

/*
 * Form-aware Mega-route lookup for the selected executable.
 *
 * GetKeyTiming The retail timing lookup USUM indexes a/0/1/5 only by national species.  The expanded archive
 * mirrors the personal archive instead, with routes for a nonzero source form
 * stored on that form's personal-data member.  These helpers translate the
 * current species/form pair through the personal record lookup before loading the
 * Mega table.
 *
 * This is required for:
 *   - Battle Bond Greninja
 *   - Eternal Flower Floette
 *   - Complete Zygarde
 *   - female Meowstic
 *   - original-color Magearna
 *   - Droopy and Stretchy Tatsugiri
 */

.section .text

/*
 * Replaces the Mega route counter in full.
 *
 * Entry:
 *   r0 = pointer to Pokémon data
 *
 * Return:
 *   r0 = number of routes on the current form's Mega-table member
 */
.global mega_form_count_by_personal
.type mega_form_count_by_personal, %function
mega_form_count_by_personal:
    push    {r4, r5, r6, lr}
    ldr     r4, [r0, #12]           /* record pointer */
    mov     r0, r4
    bl      READ_SPECIES
    mov     r5, r0
    mov     r0, r4
    bl      READ_FORM
    mov     r1, r0
    mov     r0, r5
    bl      FIND_PERSONAL_RECORD
    bl      LOAD_MEGA_ROUTES
    bl      COUNT_MEGA_ROUTES
    pop     {r4, r5, r6, pc}
.size mega_form_count_by_personal, . - mega_form_count_by_personal

/*
 * Replaces the Mega route loader call inside
 * the Mega form lookup.
 *
 * Entry:
 *   r0 = species
 *   sl = current form, retained by the stock caller
 *
 * The tail call preserves the original call's link register so control
 * returns immediately after the displaced Mega route loader call.
 */
.global mega_load_current_personal
.type mega_load_current_personal, %function
mega_load_current_personal:
    push    {r4, lr}
    mov     r1, sl
    bl      FIND_PERSONAL_RECORD
    pop     {r4, lr}
    b       LOAD_MEGA_ROUTES
.size mega_load_current_personal, . - mega_load_current_personal
