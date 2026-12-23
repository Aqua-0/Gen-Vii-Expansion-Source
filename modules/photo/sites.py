SITES={
    'Finder':{0x753c:'mov r2,#0x330000'},
    'FinderStudioCapture':{0x10c34:'mov r2,#0x2500000',0x10cc4:'mov r2,#0x1500000'},
    'FinderStudioDecoration':{0x5208:'mov r2,#0x2500000',0x5298:'mov r2,#0x1500000'},
    'FinderStudioViewer':{
        0x994:'.word 1678',0x221c:'mov r2,#40,16',
        # Keep the outer heap in r6 during the decoration parameter copy.
        0x29a0:'ldm r5,{r0-r3,r7,r9,r10,r12}',0x29a8:'stm lr,{r0-r3,r7,r9,r10,r12}',
        0x29d4:'mov r1,r6',0x5038:'mov r2,#0x1b0000',0xa0d8:'.word 0x14f8000',
        0xaf34:'sub r6,r1,#1',0xaf40:'cmp r6,#1024\n addls r6,r6,#1\n bls 0xaf6c',
        0x12124:'.word 0x1b0000'},
    'MyAlbum':{0x3388:'mov r1,#0x1b40000',0x7a80:'mov r2,#0x1700000'},
}
