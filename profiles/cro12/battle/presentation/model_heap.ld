reserve_check_resume = 0x330dc;
SECTIONS {
 .budget_site 0x330d8 : { *(.budget_site) }
 .keep_size 0x337d8 : { *(.keep_size) }
 .final_size 0x337f0 : { *(.final_size) }
 .budget 0x11c000 : { *(.budget) }
}
ASSERT(SIZEOF(.budget) <= 0x28, "Model budget patch exceeds its slot")
