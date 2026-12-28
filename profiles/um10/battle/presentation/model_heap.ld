reserve_check_resume = 0x3328c;
trainer_resume = 0x32f94;
SECTIONS {
 .royal_site 0x32f90 : { *(.royal_site) }
 .royal 0x11b080 : { *(.royal) }
 .budget_site 0x33288 : { *(.budget_site) }
 .keep_size 0x33988 : { *(.keep_size) }
 .final_size 0x339a0 : { *(.final_size) }
 .budget 0x11b000 : { *(.budget) }
}
ASSERT(SIZEOF(.budget) <= 0x80, "Model budget patch exceeds its slot")
ASSERT(SIZEOF(.royal) <= 0x80, "Royal budget exceeds its slot")
