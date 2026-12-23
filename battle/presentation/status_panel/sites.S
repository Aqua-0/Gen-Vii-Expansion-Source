.section .p6aad4,"ax"
@ Refresh native status rows
bl status_prune
.section .p6ac10,"ax"
@ Show expansion effects on the selected battler
b status_append
