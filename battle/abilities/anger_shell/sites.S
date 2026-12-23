.section .p111ba8,"ax"
@ Anger Shell
b check_anger_shell_hp_crossing
.section .p114c9c,"ax"
@ Anger Shell skip stale pre-hit flag
b PATCH_RUNTIME_POST_HIT_PARENT
