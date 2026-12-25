SECTIONS
{
  . = 0xfe000; .text.move_alias : { *(.text.move_alias) }
  . = 0xfe300; .text.ability_dispatch : { *(.text.ability_dispatch) }
  . = 0xfe400; .text.ability_handler : { *(.text.ability_handler) }
  . = 0xfe500; .text.dragonize_type : { *(.text.dragonize_type) }
  . = 0xfe5a0; .text.dragonize_power : { *(.text.dragonize_power) }
  . = 0xfe640; .text.move_handler_alias : { *(.text.move_handler_alias) }
  . = 0xfe680; .text.moxie_entry : { *(.text.moxie_entry) }
  . = 0xfe6a0; .text.moxie_rank : { *(.text.moxie_rank) }
  . = 0xfe6c0; .text.ice_scales : { *(.text.ice_scales) }
  . = 0xfe740; .text.earth_eater : { *(.text.earth_eater) }
  . = 0xfe7c0; .text.steam_engine : { *(.text.steam_engine) }
  . = 0xfe880; .text.well_baked : { *(.text.well_baked) }

  . = 0xfea00; .text.storm_alias : { *(.text.storm_alias) }
  . = 0xfee00; .text.storm_handler_alias : { *(.text.storm_handler_alias) }
  . = 0xfee80; .text.storm_storm_hide : { *(.text.storm_storm_hide) }
  . = 0xfeec0; .text.storm_storm_sun : { *(.text.storm_storm_sun) }
  . = 0xfef00; .text.storm_bulletproof : { *(.text.storm_bulletproof) }

  . = 0xff000; .text.power_alias : { *(.text.power_alias) }
  . = 0xff800; .text.power_handler_alias : { *(.text.power_handler_alias) }
  . = 0xff940; .text.power_hard_press_capture : { *(.text.power_hard_press_capture) }
  . = 0xff980; .text.power_hard_press_power : { *(.text.power_hard_press_power) }
  . = 0xff9c0; .text.power_reckless : { *(.text.power_reckless) }

  . = 0xffa00; .text.terrain_alias : { *(.text.terrain_alias) }
  . = 0xffc00; .text.terrain_handler_alias : { *(.text.terrain_handler_alias) }
  . = 0xffe00; .text.terrain_event_entry : { *(.text.terrain_event_entry) }
  . = 0xffe80; .text.terrain_dispatch : { *(.text.terrain_dispatch) }
  . = 0x100a00; .text.terrain_spite_cap : { *(.text.terrain_spite_cap) }
  . = 0x100a80; .text.terrain_powder : { *(.text.terrain_powder) }

  . = 0x100b00; .text.damage_alias : { *(.text.damage_alias) }
  . = 0x100c80; .text.damage_handler_alias : { *(.text.damage_handler_alias) }
  . = 0x100e00; .text.damage_event_entry : { *(.text.damage_event_entry) }
  . = 0x100e80; .text.damage_dispatch : { *(.text.damage_dispatch) }
  . = 0x101600; .text.damage_selector : { *(.text.damage_selector) }
  . = 0x101800; .text.damage_bite : { *(.text.damage_bite) }

  . = 0x101900; .text.entry_ability_dispatch : { *(.text.entry_ability_dispatch) }
  . = 0x101a00; .text.entry_ability_power : { *(.text.entry_ability_power) }
  . = 0x101c00; .text.entry_ability_guard : { *(.text.entry_ability_guard) }
  . = 0x101d00; .text.entry_ability_sand_spit : { *(.text.entry_ability_sand_spit) }
  . = 0x101e00; .text.entry_ability_entry : { *(.text.entry_ability_entry) }
  . = 0x102300; .text.entry_ability_pastel_guard : { *(.text.entry_ability_pastel_guard) }
  . = 0x102400; .text.entry_ability_pastel_failed : { *(.text.entry_ability_pastel_failed) }
  . = 0x102600; .text.pastel_veil_sleep_check : { *(.text.pastel_veil_sleep_check) }
  . = 0x102680; .text.entry_ability_redirect_helper : { *(.text.entry_ability_redirect_helper) }
  . = 0x102700; .text.entry_ability_move_redirect : { *(.text.entry_ability_move_redirect) }
  . = 0x102780; .text.entry_ability_ability_redirect : { *(.text.entry_ability_ability_redirect) }
  . = 0x102800; .text.entry_ability_unseen_fist : { *(.text.entry_ability_unseen_fist) }

  . = 0x102900; .text.effect_move_alias : { *(.text.effect_move_alias) }
  . = 0x102e00; .text.effect_handler_alias : { *(.text.effect_handler_alias) }
  . = 0x103200; .text.effect_event_entry : { *(.text.effect_event_entry) }
  . = 0x103300; .text.effect_dispatch : { *(.text.effect_dispatch) }
  . = 0x111000; .text.effect_ability_alias : { *(.text.effect_ability_alias) }
  . = 0x111100; .text.effect_redirect : { *(.text.effect_redirect) }
  . = 0x111300; .text.effect_bite : { *(.text.effect_bite) }
  . = 0x111380; .text.effect_bullet : { *(.text.effect_bullet) }
  . = 0x111400; .text.effect_entry_fix : { *(.text.effect_entry_fix) }
  . = 0x111500; .text.extended_abilities : { *(.text.extended_abilities) }

  . = 0x114400; .text.zygarde_nihil : { *(.text.zygarde_nihil) }
  . = 0x1144e0; .text.runtime_fixes : { *(.text.runtime_fixes) }
  . = 0x114600; .text.extended_commander : { *(.text.extended_commander) }
  . = 0x114c00; .text.extended_good_as_gold : { *(.text.extended_good_as_gold) }
  . = 0x114ca0; .text.extended_drive : { *(.text.extended_drive) }
  . = 0x115100; .text.runtime_gas_reactivation : { *(.text.runtime_gas_reactivation) }
  . = 0x115400; .text.runtime_post_hit_fixes : { *(.text.runtime_post_hit_fixes) }
  . = 0x115800; .text.runtime_ability_windows : { *(.text.runtime_ability_windows) }

  . = 0x117000; .text.unified_messages : { *(.text.unified_messages) }
  ASSERT(. <= 0x11d000, "message reserve overflow")
  /DISCARD/ : { *(.ARM.attributes) *(.comment) *(.note*) }
}
