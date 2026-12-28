reserve_check_resume = 0x330dc;
trainer_resume = 0x32de4;
SECTIONS {
 .royal_site 0x32de0 : { *(.royal_site) }
 .royal 0x11c080 : { *(.royal) }
 .budget_site 0x330d8 : { *(.budget_site) }
 .keep_size 0x337d8 : { *(.keep_size) }
 .final_size 0x337f0 : { *(.final_size) }
 .budget 0x11c000 : { *(.budget) }
}
ASSERT(SIZEOF(.budget) <= 0x80, "Model budget patch exceeds its slot")
ASSERT(SIZEOF(.royal) <= 0x80, "Royal budget exceeds its slot")
