stock_bypass_table = 0xb728c;
plate_affinity = 0x7f580;
plate_combine = 0x7f57c;
plate_usable = 0x60160;
plate_damage = 0x18684;
plate_set_type = 0x8de48;
plate_get_type = 0x8e1a0;
plate_set_form = 0x8ed7c;
plate_read_field = 0x92a00;
plate_fainted = 0x93cc0;
plate_command = 0x8901c;
plate_stock_check = 0xb71cc;
stock_item_search = 0x824e0;
stock_item_return = 0x82544;
effective_weather = 0x84edc;
cloak_status = 0xd8508;
cloak_damage = 0xd84cc;
cloak_effect = 0xd9a5c;
cloak_reaction = 0xd8f84;
cloak_hit = 0xdcd54;
request_consumption = 0x89fe8;
mark_activation = 0x61264;
can_eject = 0x613e0;
party_progress = 0x5bbd6c;
battle_take_hp = 0x90dc0;
SECTIONS
{
  .substitute_notice 0x1e298 : { *(.substitute_notice) }
  .binding_notice 0xcb410 : { *(.binding_notice) }
  .move_weather_entry 0x7b9f0 : { *(.move_weather_entry) }
  .evo_critical 0x18b94 : { *(.evo_critical) }
  .evo_copy 0x29078 : { *(.evo_copy) }
  .evo_setup 0x61c88 : { *(.evo_setup) }
  .evo_hp 0x84e68 : { *(.evo_hp) }
  .evo_faint 0x90de4 : { *(.evo_faint) }
  .evo_zero 0x91704 : { *(.evo_zero) }
  .plate_RuntimeHook 0x152ec : { *(.plate_RuntimeHook) }
  .plate_AiCanBenchHook 0x26068 : { *(.plate_AiCanBenchHook) }
  .plate_UnremovableHook 0x6b19c : { *(.plate_UnremovableHook) }
  .plate_UITypeHook 0x6db0c : { *(.plate_UITypeHook) }
  .plate_AiAffinityHook 0x7b8d8 : { *(.plate_AiAffinityHook) }
  .plate_AiDamageAffinityHook 0x7bd4c : { *(.plate_AiDamageAffinityHook) }
  .plate_AiDamageParamHook 0x7bda0 : { *(.plate_AiDamageParamHook) }
  .plate_AiDamageCallHook 0x7bdd0 : { *(.plate_AiDamageCallHook) }
  .item_shield_filter 0x966b8 : { *(.item_shield_filter) }
  .item_swift_swim 0xd4c04 : { *(.item_swift_swim) }
  .item_chlorophyll 0xd7c70 : { *(.item_chlorophyll) }
  .item_solar_power 0xdc2ec : { *(.item_solar_power) }
  .item_harvest 0xd6554 : { *(.item_harvest) }
  .item_growth 0xc469c : { *(.item_growth) }
  .item_solar_beam 0xcdb04 : { *(.item_solar_beam) }
  .item_weather_ball_type 0xce4d0 : { *(.item_weather_ball_type) }
  .item_weather_ball_power 0xcdcfc : { *(.item_weather_ball_power) }
  .item_weather_ball_check 0xcdd0c : { *(.item_weather_ball_check) }
  .item_rain_dish 0xd18ac : { *(.item_rain_dish) }
  .item_leaf_guard 0xd71ec : { *(.item_leaf_guard) }
  .item_hydration 0xd7398 : { *(.item_hydration) }
  .item_dry_skin_sun 0xd52b8 : { *(.item_dry_skin_sun) }
  .item_dry_skin_rain 0xd52cc : { *(.item_dry_skin_rain) }
  .item_skin_sun 0xd74f4 : { *(.item_skin_sun) }
  .item_skin_rain 0xd7508 : { *(.item_skin_rain) }
  .item_solar_recoil 0xdb8cc : { *(.item_solar_recoil) }
  .item_solar_chip 0xdc964 : { *(.item_solar_chip) }
  .item_forecast 0xdb024 : { *(.item_forecast) }
  .item_forecast_entry 0xddcd4 : { *(.item_forecast_entry) }
  .item_flower_attack 0xdb4c0 : { *(.item_flower_attack) }
  .item_flower_defense 0xdb438 : { *(.item_flower_defense) }
  .item_flower_stat 0xdbf50 : { *(.item_flower_stat) }
  .item_flower_ally 0xdc724 : { *(.item_flower_ally) }
  .item_flower_friend 0xde42c : { *(.item_flower_friend) }
  .item_weather 0x188e8 : { *(.item_weather) }
  .item_miss 0x1d55c : { *(.item_miss) }
  .item_registration 0x824dc : { *(.item_registration) }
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

  .text.battle_notices 0x116800 : { *(.text.battle_notices) }
  ASSERT(SIZEOF(.text.battle_notices) <= 0x800, "Battle notices exceed reserved space")
  . = 0x117000; .text.unified_messages : { *(.text.unified_messages) }
  ASSERT(. <= 0x11d000, "message reserve overflow")
  .text.held_items 0x11d000 : { *(.text.held_items) }
  ASSERT(. <= 0x11d800, "Held items overflow")
  .text.legend_plate 0x11d800 : { *(.text.legend_plate) }
  ASSERT(. <= 0x11dd80, "Legend Plate overflow")
  .text.battle_evolution 0x11dd80 : { *(.text.battle_evolution) }
  ASSERT(. <= 0x11e000, "Battle evolution overflow")
  /DISCARD/ : { *(.ARM.attributes) *(.comment) *(.note*) }
}
