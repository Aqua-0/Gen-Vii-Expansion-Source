/* Start with the user in the cure list. Move 850 stops there. The team path
 * appends active allies and writes the final count at +17.
 */
queue_team_status_cure:
    cmp r6,#42
    bne PATCH_FINISH_FIELD_MOVE_EVENT
    bl PATCH_EVENT_BATTLER_IS_MOVE_USER
    cmp r0,#0
    beq PATCH_FINISH_FIELD_MOVE_EVENT
    mov r0,#18
    bl READ_EVENT_FIELD
    cmp r0,r7
    bne PATCH_FINISH_FIELD_MOVE_EVENT
    mov r0,r5
    mov r1,#10
    mov r2,r8
    bl BEGIN_BATTLE_EFFECT
    mov r11,r0
    mov r0,#42
    strb r0,[r11,#4]
    strb r8,[r11,#5]
    mov r9,#1
    ldr ip,=850
    cmp r7,ip
    beq cure_done
    mov r10,#0
cure_scan:
    cmp r10,r8
    beq cure_next
    mov r0,r5
    mov r1,r10
    bl PATCH_FIND_ACTIVE_BATTLER
    cmp r0,#0
    beq cure_next
    ldr r0,[r5,#4]
    mov r1,r8
    mov r2,r10
    bl ARE_ALLIES
    cmp r0,#0
    addne r1,r11,r9
    strbne r10,[r1,#5]
    addne r9,r9,#1
cure_next:
    add r10,r10,#1
    cmp r10,#24
    blo cure_scan
cure_done:
    strb r9,[r11,#17]
    mov r0,r5
    mov r1,r11
    bl COMMIT_BATTLE_EFFECT
    b PATCH_FINISH_FIELD_MOVE_EVENT
