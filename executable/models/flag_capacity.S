.section .p342e90,"ax"
    add r1, r0, #0x1100    @ MODEL FLAGS

@ The Egg flag is a boolean. A set flag selects Egg (1026) instead of Meltan (808).
.section .egg_model,"ax"
    lsls r0, r0, #10
    addne r0, r0, #2
