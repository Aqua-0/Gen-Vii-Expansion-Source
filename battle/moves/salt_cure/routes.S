.section .p7a46c,"ax"
    b PATCH_SALT_EFFECT_GATE    @ salt_effect_gate
.section .p103f00,"ax"
    bl PATCH_SALT_CURE_VISUAL    @ Salt Cure visual
.section .p117620,"ax"
    b PATCH_SALT_EFFECT_ID    @ salt_effect_id
.section .p103f08,"ax"
    b PATCH_UNIFIED_EFFECT_ADD_SALT_CURE_STATE    @ unified_effect_add_salt_cure_state
