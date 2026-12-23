/* Keep the single animation path for ten hits. Only Population Bomb
   bypasses the Parental Bond quarter multiplier on subsequent hits. */
bomb_ratio:
    beq BATTLE_TARGET_025010
    ldrh r0,[r5]
    ldr ip,=860
    cmp r0,ip
    moveq r0,#4096
    movne r0,#1024
    b BATTLE_TARGET_024EFC
.ltorg
