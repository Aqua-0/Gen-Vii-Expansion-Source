/* Extend the bite and projectile checks separately. Each fallback resumes the
 * matching retail lookup.
 */
.section .text.effect_bite, "ax", %progbits
.global effect_bite_classifier
.type effect_bite_classifier, %function
effect_bite_classifier:
    ldr     ip, =746
    cmp     r0, ip
    beq     1f
    ldr     ip, =755
    cmp     r0, ip
    bne     2f
1:
    mov     r0, #1
    bx      lr
2:
    mov     r2, #8
    b       FINAL_BITE_TABLE_CONTINUE
    .ltorg
.size effect_bite_classifier, . - effect_bite_classifier

.section .text.effect_bullet, "ax", %progbits
.global effect_bullet_classifier
.type effect_bullet_classifier, %function
effect_bullet_classifier:
    ldr     ip, =780
    cmp     r0, ip
    beq     1f
    ldr     ip, =903
    cmp     r0, ip
    bne     2f
1:
    mov     r0, #1
    bx      lr
2:
    mov     r2, #24
    b       FINAL_BULLET_TABLE_CONTINUE
    .ltorg
.size effect_bullet_classifier, . - effect_bullet_classifier
