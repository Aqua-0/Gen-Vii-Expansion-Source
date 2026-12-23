/*
 * Replaces the visual-start call site in
 * the client form change handler.
 *
 * The server must still send SC_ACT_CHANGE_FORM so the client's mirrored
 * BTL_POKEPARAM and public form information become Hero form.  During
 * MEMBER_OUT_FIXED, however, Palafin's model has already been removed.  The
 * stock visual path tries to reload and animate that vacated slot, producing
 * an orphan Hero model and invalid view accesses.  Mark this one command
 * complete without starting or waiting on a field animation.  Every other
 * form change executes the displaced stock call.
 *
 * Retail register contract at 0x7f10:
 *   r4 = BTL_CLIENT*
 *   r5 = sequence counter*
 *   r7 = updated client BTL_POKEPARAM*
 *   r9 = mapped view position
 */
.global expanded_ability_client_change_form_route
.type expanded_ability_client_change_form_route, %function
expanded_ability_client_change_form_route:
    ldrh    r0, [r7, #FINAL_BPP_SPECIES]
    ldr     ip, =964
    cmp     r0, ip
    bne     1f
    ldrb    r0, [r7, #FINAL_BPP_FORM]
    cmp     r0, #1
    bne     1f

    /* The common tail increments once more, taking sequence 1 directly to 2. */
    mov     r0, #1
    str     r0, [r5]
    b       REM_CLIENT_CHANGE_FORM_CONTINUE
1:
    ldr     r0, [r4, #0xb00]
    mov     r1, r9
    bl      REM_CLIENT_CHANGE_FORM_START
    b       REM_CLIENT_CHANGE_FORM_CONTINUE

    .ltorg
.size expanded_ability_event_dispatch, . - expanded_ability_event_dispatch
