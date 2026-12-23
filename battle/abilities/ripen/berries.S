/* These hooks run inside the individual berry calculations. Preserve the
 * caller's registers while checking effective ability 247, then use the
 * comparison flags after the pop to adjust the result.
 */

ripen_oran_handler:
    push {r0-r3,ip,lr}
    ldrh r0,[r6,#56]
cmp r0,#155
bne 1f
    mov r0,r8
    mov r1,r5
    bl LOOK_UP_BATTLER
    mov r1,#17
    bl READ_BATTLER_FIELD
    cmp r0,#247
1:  pop {r0-r3,ip,lr}
    lsleq r0,r0,#1
    strh r0,[r4,#4]
    b RIPEN_ORAN_RETURN

ripen_sitrus_handler:
    push {r0-r3,ip,lr}
    
    mov r0,r9
    mov r1,r5
    bl LOOK_UP_BATTLER
    mov r1,#17
    bl READ_BATTLER_FIELD
    cmp r0,#247
1:  pop {r0-r3,ip,lr}
    lsleq r0,r0,#1
    strh r0,[r4,#4]
    b RIPEN_SITRUS_RETURN

ripen_figy_family_handler:
    push {r0-r3,ip,lr}
    
    mov r0,r10
    mov r1,r5
    bl LOOK_UP_BATTLER
    mov r1,#17
    bl READ_BATTLER_FIELD
    cmp r0,#247
1:  pop {r0-r3,ip,lr}
    lsleq r0,r0,#1
    strh r0,[r4,#4]
    b RIPEN_FIGY_FAMILY_RETURN

ripen_enigma_handler:
    push {r0-r3,ip,lr}
    
    mov r0,r7
    mov r1,r4
    bl LOOK_UP_BATTLER
    mov r1,#17
    bl READ_BATTLER_FIELD
    cmp r0,#247
1:  pop {r0-r3,ip,lr}
    lsleq r0,r0,#1
    strh r0,[r5,#4]
    b RIPEN_ENIGMA_RETURN

ripen_leppa_handler:
    push {r0-r3,ip,lr}
    
    mov r0,r6
    mov r1,r7
    bl LOOK_UP_BATTLER
    mov r1,#17
    bl READ_BATTLER_FIELD
    cmp r0,#247
1:  pop {r0-r3,ip,lr}
    moveq r1,#20
    movne r1,#10
    b RIPEN_LEPPA_RETURN

ripen_type_resistance_handler:
    push {r0-r3,ip,lr}
    
    mov r0,r8
    mov r1,r4
    bl LOOK_UP_BATTLER
    mov r1,#17
    bl READ_BATTLER_FIELD
    cmp r0,#247
1:  pop {r0-r3,ip,lr}
    moveq r1,#1024
    movne r1,#2048
    b RIPEN_TYPE_RESISTANCE_RETURN

ripen_jaboca_and_rowap_handler:
    push {r0-r3,ip,lr}
    
    mov r0,r9
    mov r1,r5
    bl LOOK_UP_BATTLER
    mov r1,#17
    bl READ_BATTLER_FIELD
    cmp r0,#247
1:  pop {r0-r3,ip,lr}
    lsreq r1,r8,#1
    movne r1,r8
    b RIPEN_JABOCA_AND_ROWAP_RETURN

ripen_micle_handler:
    push {r0-r3,ip,lr}
    
    mov r0,r6
    mov r1,r5
    bl LOOK_UP_BATTLER
    mov r1,#17
    bl READ_BATTLER_FIELD
    cmp r0,#247
1:  pop {r0-r3,ip,lr}
    moveq r2,#140
    movne r2,#120
    b RIPEN_MICLE_RETURN

ripen_temporary_micle_handler:
    push {r0-r3,ip,lr}
    
    mov r0,r7
    mov r1,r5
    bl LOOK_UP_BATTLER
    mov r1,#17
    bl READ_BATTLER_FIELD
    cmp r0,#247
1:  pop {r0-r3,ip,lr}
    moveq r2,#140
    movne r2,#120
    b RIPEN_TEMPORARY_MICLE_RETURN

ripen_liechi_handler:
    push {r0-r3,ip,lr}
    
    mov r0,r6
    mov r1,r4
    bl LOOK_UP_BATTLER
    mov r1,#17
    bl READ_BATTLER_FIELD
    cmp r0,#247
1:  pop {r0-r3,ip,lr}
    lsleq ip,r2,#1
movne ip,r2
    strb ip,[r0,#17]
    b RIPEN_LIECHI_RETURN

ripen_ganlon_handler:
    push {r0-r3,ip,lr}
    
    mov r0,r6
    mov r1,r4
    bl LOOK_UP_BATTLER
    mov r1,#17
    bl READ_BATTLER_FIELD
    cmp r0,#247
1:  pop {r0-r3,ip,lr}
    lsleq ip,r2,#1
movne ip,r2
    strb ip,[r0,#17]
    b RIPEN_GANLON_RETURN

ripen_salac_handler:
    push {r0-r3,ip,lr}
    
    mov r0,r6
    mov r1,r4
    bl LOOK_UP_BATTLER
    mov r1,#17
    bl READ_BATTLER_FIELD
    cmp r0,#247
1:  pop {r0-r3,ip,lr}
    lsleq ip,r2,#1
movne ip,r2
    strb ip,[r0,#17]
    b RIPEN_SALAC_RETURN

ripen_petaya_handler:
    push {r0-r3,ip,lr}
    
    mov r0,r6
    mov r1,r4
    bl LOOK_UP_BATTLER
    mov r1,#17
    bl READ_BATTLER_FIELD
    cmp r0,#247
1:  pop {r0-r3,ip,lr}
    lsleq ip,r2,#1
movne ip,r2
    strb ip,[r0,#17]
    b RIPEN_PETAYA_RETURN

ripen_apicot_handler:
    push {r0-r3,ip,lr}
    
    mov r0,r6
    mov r1,r4
    bl LOOK_UP_BATTLER
    mov r1,#17
    bl READ_BATTLER_FIELD
    cmp r0,#247
1:  pop {r0-r3,ip,lr}
    lsleq ip,r2,#1
movne ip,r2
    strb ip,[r0,#17]
    b RIPEN_APICOT_RETURN

ripen_starf_handler:
    push {r0-r3,ip,lr}
    
    mov r0,r8
    mov r1,r4
    bl LOOK_UP_BATTLER
    mov r1,#17
    bl READ_BATTLER_FIELD
    cmp r0,#247
1:  pop {r0-r3,ip,lr}
    lsleq ip,r2,#1
movne ip,r2
    strb ip,[r1,#17]
    b RIPEN_STARF_RETURN

ripen_kee_handler:
    push {r0-r3,ip,lr}
    
    mov r0,r5
    mov r1,r4
    bl LOOK_UP_BATTLER
    mov r1,#17
    bl READ_BATTLER_FIELD
    cmp r0,#247
1:  pop {r0-r3,ip,lr}
    lsleq ip,r2,#1
movne ip,r2
    strb ip,[r1,#17]
    b RIPEN_KEE_RETURN

ripen_maranga_handler:
    push {r0-r3,ip,lr}
    
    mov r0,r5
    mov r1,r4
    bl LOOK_UP_BATTLER
    mov r1,#17
    bl READ_BATTLER_FIELD
    cmp r0,#247
1:  pop {r0-r3,ip,lr}
    lsleq ip,r2,#1
movne ip,r2
    strb ip,[r1,#17]
    b RIPEN_MARANGA_RETURN
