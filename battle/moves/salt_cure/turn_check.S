.syntax unified
.arm

.section .text.salt_turncheck_entry, "ax", %progbits
    b salt_cure_turncheck_gate

.section .text.salt_turncheck_gate, "ax", %progbits
salt_cure_turncheck_gate:
    /* TURNCHECK_END is inside residual processing, before experience,
     * showdown and replacement selection. TURN_END (216) is too late.
     * Turn-check events run once globally (POKEID=31), then per battler;
     * only the persistent factor's dependent battler may take this tick.
     */
    cmp r6, #143
    bne PATCH_FINISH_MOVE_EVENT             /* finish_move_event */
    mov r0, #2              /* BTL_EVAR_POKEID */
    bl READ_EVENT_FIELD
    cmp r0, r8              /* factor owner ID */
    bne PATCH_FINISH_MOVE_EVENT
    mov r9, r8
    b RESUME_SALT_CURE_TARGET_CHECKS              /* original active/dead/type/damage checks */
