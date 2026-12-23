.syntax unified
.arm
@ Slot validation and the Bag compare reconstructed ability IDs.
@ Keep bit 8 so IDs such as 306 and 50 remain distinct.
.section .saved_slot,"ax"
    uxth r0, r0
.section .bag_first,"ax"
    uxth r4, r0
.section .bag_second,"ax"
    uxth r6, r0
.section .bag_hidden,"ax"
    uxth r5, r0
