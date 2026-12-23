/* Several abilities use the same entry callback. Route by ID at +0x38 and
 * restore the original argument for Sand Stream.
 */
.section .text.entry_ability_entry, "ax", %progbits
.global entry_ability_entry_handler
.type entry_ability_entry_handler, %function
entry_ability_entry_handler:
    ldrh    ip, [r0, #0x38]
    cmp     ip, #45
    beq     entry_ability_sand_stream_original

    cmp     ip, #251
    beq     entry_ability_screen_cleaner
    sub     ip, ip, #0x100
    cmp     ip, #1
    beq     entry_ability_pastel_veil_entry
    cmp     ip, #5
    beq     entry_ability_curious_medicine
    bx      lr

entry_ability_sand_stream_original:
    mov     r0, r1
    b       SAND_STREAM_CONTINUE
