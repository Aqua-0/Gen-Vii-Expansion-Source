def preview(mode,flag):
    return f"""mov {mode}, #4
    str {mode}, [sp]
    mov r0, #0x440000
    str r0, [sp,#4]
    strb {flag}, [sp,#8]
    mov r0,r0
    mov r0,r0"""

SITES={
    'Box':{0x1055c:preview('r11','r9'),0x12064:preview('r5','r6')},
    'Status':{
        0x6504:'.inst 0xe320f000 @ Meltan summary cry NOP',
        # Summary has its own model heap. Keep the four flags zero and
        # request the same 4.25 MiB as Box for large HOME models.
        0xaab4:"""str r0, [sp]
        mov r2, #0x440000
        str r2, [sp, #4]
        nop
        nop""",
    },
}
