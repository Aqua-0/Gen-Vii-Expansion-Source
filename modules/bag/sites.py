def bag_sites(coins):
    return {
        0x1824:f'bl {coins:#x}', 0x9988:f'bl {coins:#x}', 0xdc98:f'bl {coins:#x}',
        0x13084:f'bl {coins + 0x6c:#x}',  # consume coins on successful evolution
        0x6f90:'b 0x160f4', 0x723c:'b 0x161e0',  # check and execute fusion
        0x7afc:'bl 0x162b8', 0x85c8:'bl 0x162b8',  # keep Reins
        0xdde4:'b 0x17004', 0xf150:'b 0x17000', 0x59c8:'b 0x17008',
    }
