reserve_check_resume = 0x3328c;
SECTIONS {
 .budget_site 0x33288 : { *(.budget_site) }
 .keep_size 0x33988 : { *(.keep_size) }
 .final_size 0x339a0 : { *(.final_size) }
 .budget 0x11b000 : { *(.budget) }
}
ASSERT(SIZEOF(.budget) <= 0x28, "Model budget patch exceeds its slot")
