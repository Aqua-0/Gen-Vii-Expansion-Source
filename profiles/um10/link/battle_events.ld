SECTIONS
{
  . = 0x000fd000; .text.move_alias : { *(.text.move_alias) }
  . = 0x000fd300; .text.ability_dispatch : { *(.text.ability_dispatch) }
  . = 0x000fd400; .text.ability_handler : { *(.text.ability_handler) }
  . = 0x000fd500; .text.dragonize_type : { *(.text.dragonize_type) }
  . = 0x000fd5a0; .text.dragonize_power : { *(.text.dragonize_power) }
  . = 0x000fd640; .text.move_handler_alias : { *(.text.move_handler_alias) }
  . = 0x000fd680; .text.moxie_entry : { *(.text.moxie_entry) }
  . = 0x000fd6a0; .text.moxie_rank : { *(.text.moxie_rank) }
  . = 0x000fd6c0; .text.ice_scales : { *(.text.ice_scales) }
  . = 0x000fd740; .text.earth_eater : { *(.text.earth_eater) }
  . = 0x000fd7c0; .text.steam_engine : { *(.text.steam_engine) }
  . = 0x000fd880; .text.well_baked : { *(.text.well_baked) }

  . = 0x000fda00; .text.storm_alias : { *(.text.storm_alias) }
  . = 0x000fde00; .text.storm_handler_alias : { *(.text.storm_handler_alias) }
  . = 0x000fde80; .text.storm_storm_hide : { *(.text.storm_storm_hide) }
  . = 0x000fdec0; .text.storm_storm_sun : { *(.text.storm_storm_sun) }
  . = 0x000fdf00; .text.storm_bulletproof : { *(.text.storm_bulletproof) }

  . = 0x000fe000; .text.power_alias : { *(.text.power_alias) }
  . = 0x000fe800; .text.power_handler_alias : { *(.text.power_handler_alias) }
  . = 0x000fe940; .text.power_hard_press_capture : { *(.text.power_hard_press_capture) }
  . = 0x000fe980; .text.power_hard_press_power : { *(.text.power_hard_press_power) }
  . = 0x000fe9c0; .text.power_reckless : { *(.text.power_reckless) }

  . = 0x000fea00; .text.terrain_alias : { *(.text.terrain_alias) }
  . = 0x000fec00; .text.terrain_handler_alias : { *(.text.terrain_handler_alias) }
  . = 0x000fee00; .text.terrain_event_entry : { *(.text.terrain_event_entry) }
  . = 0x000fee80; .text.terrain_dispatch : { *(.text.terrain_dispatch) }
  . = 0x000ffa00; .text.terrain_spite_cap : { *(.text.terrain_spite_cap) }
  . = 0x000ffa80; .text.terrain_powder : { *(.text.terrain_powder) }

  . = 0x000ffb00; .text.damage_alias : { *(.text.damage_alias) }
  . = 0x000ffc80; .text.damage_handler_alias : { *(.text.damage_handler_alias) }
  . = 0x000ffe00; .text.damage_event_entry : { *(.text.damage_event_entry) }
  . = 0x000ffe80; .text.damage_dispatch : { *(.text.damage_dispatch) }
  . = 0x00100600; .text.damage_selector : { *(.text.damage_selector) }
  . = 0x00100800; .text.damage_bite : { *(.text.damage_bite) }

  . = 0x00100900; .text.entry_ability_dispatch : { *(.text.entry_ability_dispatch) }
  . = 0x00100a00; .text.entry_ability_power : { *(.text.entry_ability_power) }
  . = 0x00100c00; .text.entry_ability_guard : { *(.text.entry_ability_guard) }
  . = 0x00100d00; .text.entry_ability_sand_spit : { *(.text.entry_ability_sand_spit) }
  . = 0x00100e00; .text.entry_ability_entry : { *(.text.entry_ability_entry) }
  . = 0x00101300; .text.entry_ability_pastel_guard : { *(.text.entry_ability_pastel_guard) }
  . = 0x00101400; .text.entry_ability_pastel_failed : { *(.text.entry_ability_pastel_failed) }
  . = 0x00101600; .text.pastel_veil_sleep_check : { *(.text.pastel_veil_sleep_check) }
  . = 0x00101680; .text.entry_ability_redirect_helper : { *(.text.entry_ability_redirect_helper) }
  . = 0x00101700; .text.entry_ability_move_redirect : { *(.text.entry_ability_move_redirect) }
  . = 0x00101780; .text.entry_ability_ability_redirect : { *(.text.entry_ability_ability_redirect) }
  . = 0x00101800; .text.entry_ability_unseen_fist : { *(.text.entry_ability_unseen_fist) }

  . = 0x00101900; .text.effect_move_alias : { *(.text.effect_move_alias) }
  . = 0x00101e00; .text.effect_handler_alias : { *(.text.effect_handler_alias) }
  . = 0x00102200; .text.effect_event_entry : { *(.text.effect_event_entry) }
  . = 0x00102300; .text.effect_dispatch : { *(.text.effect_dispatch) }
  . = 0x00110000; .text.effect_ability_alias : { *(.text.effect_ability_alias) }
  . = 0x00110100; .text.effect_redirect : { *(.text.effect_redirect) }
  . = 0x00110300; .text.effect_bite : { *(.text.effect_bite) }
  . = 0x00110380; .text.effect_bullet : { *(.text.effect_bullet) }
  . = 0x00110400; .text.effect_entry_fix : { *(.text.effect_entry_fix) }
  . = 0x00110500; .text.extended_abilities : { *(.text.extended_abilities) }

  . = 0x00113400; .text.zygarde_nihil : { *(.text.zygarde_nihil) }
  . = 0x001134e0; .text.runtime_fixes : { *(.text.runtime_fixes) }
  . = 0x00113600; .text.extended_commander : { *(.text.extended_commander) }
  . = 0x00113c00; .text.extended_good_as_gold : { *(.text.extended_good_as_gold) }
  . = 0x00113ca0; .text.extended_drive : { *(.text.extended_drive) }
  . = 0x00114100; .text.runtime_gas_reactivation : { *(.text.runtime_gas_reactivation) }
  . = 0x00114400; .text.runtime_post_hit_fixes : { *(.text.runtime_post_hit_fixes) }
  . = 0x00114800; .text.runtime_ability_windows : { *(.text.runtime_ability_windows) }

  . = 0x116000; .text.unified_messages : { *(.text.unified_messages) }
  ASSERT(. <= 0x11c000, "message reserve overflow")
  /DISCARD/ : { *(.ARM.attributes) *(.comment) *(.note*) }
}
