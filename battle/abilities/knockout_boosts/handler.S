/* Save the ability ID in r8 across the retail knockout check. For ID 265
 * replace the stat byte with 3 before resuming.
 */
.section .text.moxie_entry, "ax", %progbits
.global donor_moxie_entry
.type donor_moxie_entry, %function
donor_moxie_entry:
    push    {r4, r5, r6, r7, r8, lr}
    ldrh    r8, [r0, #0x38]
    b       MOXIE_ENTRY_CONTINUE
.size donor_moxie_entry, . - donor_moxie_entry

.section .text.moxie_rank, "ax", %progbits
.global donor_moxie_rank
.type donor_moxie_rank, %function
donor_moxie_rank:
    sub     ip, r8, #0x100
    cmp     ip, #9
    moveq   r2, #3
    strb    r2, [r1, #4]
    b       MOXIE_RANK_CONTINUE
.size donor_moxie_rank, . - donor_moxie_rank
