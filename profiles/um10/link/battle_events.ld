stock_bypass_table = 0xb6db4;
plate_affinity = 0x7f3c0;
plate_combine = 0x7f3bc;
plate_usable = 0x5ffdc;
plate_damage = 0x18684;
plate_set_type = 0x8dc84;
plate_get_type = 0x8dfdc;
plate_set_form = 0x8eb68;
plate_read_field = 0x92628;
plate_fainted = 0x938e8;
plate_command = 0x88e5c;
plate_stock_check = 0xb6cf4;
stock_item_search = 0x82320;
stock_item_return = 0x82384;
effective_weather = 0x84d1c;
cloak_status = 0xd7ecc;
cloak_damage = 0xd7e90;
cloak_effect = 0xd9420;
cloak_reaction = 0xd8948;
cloak_hit = 0xdc718;
request_consumption = 0x89e28;
mark_activation = 0x610e0;
can_eject = 0x6125c;
party_progress = 0x5b9d6c;
battle_take_hp = 0x909e8;
SECTIONS
{
  .substitute_notice 0x1e298 : { *(.substitute_notice) }
  .binding_notice 0xcadd4 : { *(.binding_notice) }
  .move_weather_entry 0x7b844 : { *(.move_weather_entry) }
  .evo_critical 0x18b94 : { *(.evo_critical) }
  .evo_copy 0x29078 : { *(.evo_copy) }
  .evo_setup 0x61b04 : { *(.evo_setup) }
  .evo_hp 0x84ca8 : { *(.evo_hp) }
  .evo_faint 0x90a0c : { *(.evo_faint) }
  .evo_zero 0x9132c : { *(.evo_zero) }
  .plate_RuntimeHook 0x152ec : { *(.plate_RuntimeHook) }
  .plate_AiCanBenchHook 0x26068 : { *(.plate_AiCanBenchHook) }
  .plate_UnremovableHook 0x6b018 : { *(.plate_UnremovableHook) }
  .plate_UITypeHook 0x6d988 : { *(.plate_UITypeHook) }
  .plate_AiAffinityHook 0x7b72c : { *(.plate_AiAffinityHook) }
  .plate_AiDamageAffinityHook 0x7bba0 : { *(.plate_AiDamageAffinityHook) }
  .plate_AiDamageParamHook 0x7bbf4 : { *(.plate_AiDamageParamHook) }
  .plate_AiDamageCallHook 0x7bc24 : { *(.plate_AiDamageCallHook) }
  .item_shield_filter 0x962c8 : { *(.item_shield_filter) }
  .item_swift_swim 0xd45c8 : { *(.item_swift_swim) }
  .item_chlorophyll 0xd7634 : { *(.item_chlorophyll) }
  .item_solar_power 0xdbcb0 : { *(.item_solar_power) }
  .item_harvest 0xd5f18 : { *(.item_harvest) }
  .item_growth 0xc4060 : { *(.item_growth) }
  .item_solar_beam 0xcd4c8 : { *(.item_solar_beam) }
  .item_weather_ball_type 0xcde94 : { *(.item_weather_ball_type) }
  .item_weather_ball_power 0xcd6c0 : { *(.item_weather_ball_power) }
  .item_weather_ball_check 0xcd6d0 : { *(.item_weather_ball_check) }
  .item_rain_dish 0xd1270 : { *(.item_rain_dish) }
  .item_leaf_guard 0xd6bb0 : { *(.item_leaf_guard) }
  .item_hydration 0xd6d5c : { *(.item_hydration) }
  .item_dry_skin_sun 0xd4c7c : { *(.item_dry_skin_sun) }
  .item_dry_skin_rain 0xd4c90 : { *(.item_dry_skin_rain) }
  .item_skin_sun 0xd6eb8 : { *(.item_skin_sun) }
  .item_skin_rain 0xd6ecc : { *(.item_skin_rain) }
  .item_solar_recoil 0xdb290 : { *(.item_solar_recoil) }
  .item_solar_chip 0xdc328 : { *(.item_solar_chip) }
  .item_forecast 0xda9e8 : { *(.item_forecast) }
  .item_forecast_entry 0xdd698 : { *(.item_forecast_entry) }
  .item_flower_attack 0xdae84 : { *(.item_flower_attack) }
  .item_flower_defense 0xdadfc : { *(.item_flower_defense) }
  .item_flower_stat 0xdb914 : { *(.item_flower_stat) }
  .item_flower_ally 0xdc0e8 : { *(.item_flower_ally) }
  .item_flower_friend 0xdddf0 : { *(.item_flower_friend) }
  .item_weather 0x188e8 : { *(.item_weather) }
  .item_miss 0x1d55c : { *(.item_miss) }
  .item_registration 0x8231c : { *(.item_registration) }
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

  .text.battle_notices 0x115800 : { *(.text.battle_notices) }
  ASSERT(SIZEOF(.text.battle_notices) <= 0x800, "Battle notices exceed reserved space")
  . = 0x116000; .text.unified_messages : { *(.text.unified_messages) }
  ASSERT(. <= 0x11c000, "message reserve overflow")
  .text.held_items 0x11c000 : { *(.text.held_items) }
  ASSERT(. <= 0x11c800, "Held items overflow")
  .text.legend_plate 0x11c800 : { *(.text.legend_plate) }
  ASSERT(. <= 0x11cd80, "Legend Plate overflow")
  .text.battle_evolution 0x11cd80 : { *(.text.battle_evolution) }
  ASSERT(. <= 0x11d000, "Battle evolution overflow")
  /DISCARD/ : { *(.ARM.attributes) *(.comment) *(.note*) }
}
