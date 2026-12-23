# Battle mechanics

[Abilities](#abilities) · [Moves](#moves) · [Animation phases](battle/animations/sequences.S) · [Build guide](BUILD.md)

IDs come from exact normalized English name matches. Shared mechanics and names without a match have no ID here. Each row points to source files. For table-only changes see [archive paths](archives/paths.json).

## Abilities

| Mechanic | ID | Source |
|---|---|---|
| Ability Transfer |  | [sites](battle/abilities/ability_transfer/sites.S) |
| Anger Shell | 271 | [handler](battle/abilities/anger_shell/handler.S) · [sites](battle/abilities/anger_shell/sites.S) · [threshold](battle/abilities/anger_shell/threshold.S) |
| As One | 267 | [handler](battle/abilities/as_one.S) |
| Ball Fetch | 237 | [handler](battle/abilities/ball_fetch/handler.S) · [messages](battle/abilities/ball_fetch/messages.S) · [return](battle/abilities/ball_fetch/return.S) · [routes](battle/abilities/ball_fetch/routes.S) · [sites](battle/abilities/ball_fetch/sites.S) |
| Commander | 279 | [events](battle/abilities/commander/events.S) · [handler](battle/abilities/commander/handler.S) · [routes](battle/abilities/commander/routes.S) |
| Costar | 294 | [handler](battle/abilities/costar.S) |
| Cotton Down | 238 | [handler](battle/abilities/cotton_down.S) |
| Cud Chew | 291 | [activation](battle/abilities/cud_chew/activation.S) · [handler](battle/abilities/cud_chew/handler.S) · [routes](battle/abilities/cud_chew/routes.S) |
| Curious Medicine | 261 | [handler](battle/abilities/curious_medicine.S) |
| Damage Guard |  | [handler](battle/abilities/damage_guard/handler.S) · [routes](battle/abilities/damage_guard/routes.S) |
| Damp |  | [handler](battle/abilities/damp.S) |
| Dauntless Shield | 235 | [handler](battle/abilities/dauntless_shield.S) |
| Dispatch |  | [donors](battle/abilities/dispatch/donors.S) · [entry/handler](battle/abilities/dispatch/entry/handler.S) · [entry/routes](battle/abilities/dispatch/entry/routes.S) · [events](battle/abilities/dispatch/events.S) · [post add](battle/abilities/dispatch/post_add.S) · [power and entry](battle/abilities/dispatch/power_and_entry.S) · [redirect/handler](battle/abilities/dispatch/redirect/handler.S) · [redirect/routes](battle/abilities/dispatch/redirect/routes.S) · [registration/handler](battle/abilities/dispatch/registration/handler.S) · [registration/routes](battle/abilities/dispatch/registration/routes.S) |
| Dragonize | 312 | [handler](battle/abilities/dragonize/handler.S) · [routes](battle/abilities/dragonize/routes.S) |
| Earth Eater | 297 | [handler](battle/abilities/earth_eater/handler.S) · [routes](battle/abilities/earth_eater/routes.S) |
| Eelevate | 315 | [handler](battle/abilities/eelevate.S) |
| Electromorphosis | 280 | [handler](battle/abilities/electromorphosis/handler.S) · [sites](battle/abilities/electromorphosis/sites.S) |
| Good as Gold | 283 | [bypass](battle/abilities/good_as_gold/bypass.S) · [handler](battle/abilities/good_as_gold/handler.S) · [sites](battle/abilities/good_as_gold/sites.S) · [target](battle/abilities/good_as_gold/target.S) |
| Gorilla Tactics | 255 | [handler](battle/abilities/gorilla_tactics/handler.S) · [lock](battle/abilities/gorilla_tactics/lock.S) · [routes](battle/abilities/gorilla_tactics/routes.S) |
| Guard Dog | 275 | [handler](battle/abilities/guard_dog.S) |
| Gulp Missile | 241 | [damage](battle/abilities/gulp_missile/damage.S) · [handler](battle/abilities/gulp_missile/handler.S) · [sites](battle/abilities/gulp_missile/sites.S) |
| Hadron Engine | 289 | [handler](battle/abilities/hadron_engine.S) |
| Hospitality | 299 | [handler](battle/abilities/hospitality.S) |
| Hunger Switch | 258 | [handler](battle/abilities/hunger_switch.S) |
| Ice Face | 248 | [handler](battle/abilities/ice_face.S) |
| Ice Scales | 246 | [handler](battle/abilities/ice_scales.S) |
| Intrepid Sword | 234 | [handler](battle/abilities/intrepid_sword.S) |
| Knockout Boosts |  | [handler](battle/abilities/knockout_boosts/handler.S) · [routes](battle/abilities/knockout_boosts/routes.S) |
| Libero | 236 | [handler](battle/abilities/libero.S) |
| Lingering Aroma | 268 | [handler](battle/abilities/lingering_aroma/handler.S) · [messages](battle/abilities/lingering_aroma/messages.S) · [routes](battle/abilities/lingering_aroma/routes.S) |
| Mega Sol | 313 | [handler](battle/abilities/mega_sol.S) |
| Mimicry | 250 | [handler](battle/abilities/mimicry.S) |
| Mind’s Eye | 300 | [handler](battle/abilities/minds_eye.S) |
| Mirror Armor | 240 | [handler](battle/abilities/mirror_armor/handler.S) · [reflect](battle/abilities/mirror_armor/reflect.S) · [sites](battle/abilities/mirror_armor/sites.S) |
| Mold Breaker |  | [gate](battle/abilities/mold_breaker/gate.S) · [routes](battle/abilities/mold_breaker/routes.S) |
| Mycelium Might | 298 | [handler](battle/abilities/mycelium_might/handler.S) · [order](battle/abilities/mycelium_might/order.S) · [sites](battle/abilities/mycelium_might/sites.S) |
| Neutralizing Gas | 256 | [handler](battle/abilities/neutralizing_gas/handler.S) · [reactivation](battle/abilities/neutralizing_gas/reactivation.S) · [routes](battle/abilities/neutralizing_gas/routes.S) |
| Opportunist | 290 | [handler](battle/abilities/opportunist.S) |
| Orichalcum Pulse | 288 | [handler](battle/abilities/orichalcum_pulse.S) |
| Pastel Veil | 257 | [entry](battle/abilities/pastel_veil/entry.S) · [guard](battle/abilities/pastel_veil/guard.S) · [handler](battle/abilities/pastel_veil/handler.S) · [routes](battle/abilities/pastel_veil/routes.S) |
| Perish Body | 253 | [handler](battle/abilities/perish_body/handler.S) · [sites](battle/abilities/perish_body/sites.S) |
| Piercing Drill | 311 | [damage](battle/abilities/piercing_drill/damage.S) · [handler](battle/abilities/piercing_drill/handler.S) · [sites](battle/abilities/piercing_drill/sites.S) |
| Poison Puppeteer | 310 | [after hit](battle/abilities/poison_puppeteer/after_hit.S) · [handler](battle/abilities/poison_puppeteer/handler.S) |
| Power Spot | 249 | [handler](battle/abilities/power_spot.S) |
| Protosynthesis Quark Drive |  | [drive activation](battle/abilities/protosynthesis_quark_drive/drive_activation.S) · [drive stat selection](battle/abilities/protosynthesis_quark_drive/drive_stat_selection.S) · [handler](battle/abilities/protosynthesis_quark_drive/handler.S) · [messages](battle/abilities/protosynthesis_quark_drive/messages.S) · [routes](battle/abilities/protosynthesis_quark_drive/routes.S) |
| Punk Rock | 244 | [handler](battle/abilities/punk_rock/handler.S) · [power](battle/abilities/punk_rock/power.S) · [routes](battle/abilities/punk_rock/routes.S) |
| Purifying Salt | 272 | [handler](battle/abilities/purifying_salt.S) |
| Quick Draw | 259 | [handler](battle/abilities/quick_draw/handler.S) · [timing](battle/abilities/quick_draw/timing.S) |
| Reckless |  | [handler](battle/abilities/reckless/handler.S) · [routes](battle/abilities/reckless/routes.S) |
| Ripen | 247 | [berries](battle/abilities/ripen/berries.S) · [handler](battle/abilities/ripen/handler.S) · [sites](battle/abilities/ripen/sites.S) |
| Ruin |  | [handler](battle/abilities/ruin.S) |
| Sand Spit | 245 | [handler](battle/abilities/sand_spit/handler.S) · [routes](battle/abilities/sand_spit/routes.S) |
| Screen Cleaner | 251 | [handler](battle/abilities/screen_cleaner.S) |
| Seed Sower | 269 | [handler](battle/abilities/seed_sower.S) |
| Sharpness | 292 | [handler](battle/abilities/sharpness.S) |
| Special Order | 317 | [handler](battle/abilities/special_order/handler.S) · [routes](battle/abilities/special_order/routes.S) |
| Spicy Spray | 314 | [handler](battle/abilities/spicy_spray.S) |
| Steam Engine | 243 | [handler](battle/abilities/steam_engine.S) |
| Steely Spirit | 252 | [handler](battle/abilities/steely_spirit.S) |
| Supersweet Syrup | 306 | [handler](battle/abilities/supersweet_syrup.S) |
| Supreme Overlord | 293 | [handler](battle/abilities/supreme_overlord.S) |
| Tera Shell | 308 | [handler](battle/abilities/tera_shell/handler.S) · [sites](battle/abilities/tera_shell/sites.S) |
| Tera Shift | 307 | [handler](battle/abilities/tera_shift.S) |
| Teraform Zero | 309 | [handler](battle/abilities/teraform_zero.S) |
| Thermal Exchange | 270 | [handler](battle/abilities/thermal_exchange.S) |
| Toxic Chain | 305 | [after hit](battle/abilities/toxic_chain/after_hit.S) · [handler](battle/abilities/toxic_chain/handler.S) |
| Toxic Debris | 295 | [handler](battle/abilities/toxic_debris/handler.S) · [hazard](battle/abilities/toxic_debris/hazard.S) · [messages](battle/abilities/toxic_debris/messages.S) · [routes](battle/abilities/toxic_debris/routes.S) · [sites](battle/abilities/toxic_debris/sites.S) |
| Unseen Fist | 260 | [handler](battle/abilities/unseen_fist/handler.S) · [routes](battle/abilities/unseen_fist/routes.S) |
| Wandering Spirit | 254 | [handler](battle/abilities/wandering_spirit/handler.S) · [messages](battle/abilities/wandering_spirit/messages.S) · [routes](battle/abilities/wandering_spirit/routes.S) |
| Well-Baked Body | 273 | [handler](battle/abilities/well_baked_body/handler.S) · [routes](battle/abilities/well_baked_body/routes.S) |
| Wind Power | 277 | [handler](battle/abilities/wind_power/handler.S) · [sites](battle/abilities/wind_power/sites.S) |
| Wind Rider | 274 | [entry](battle/abilities/wind_rider/entry.S) · [handler](battle/abilities/wind_rider/handler.S) · [sites](battle/abilities/wind_rider/sites.S) · [trigger](battle/abilities/wind_rider/trigger.S) |
| Zero to Hero | 278 | [handler](battle/abilities/zero_to_hero.S) |

## Moves

| Mechanic | ID | Source |
|---|---|---|
| Alluring Voice | 914 | [after hit](battle/moves/alluring_voice/after_hit.S) · [handler](battle/moves/alluring_voice/handler.S) |
| Aura Wheel | 783 | [handler](battle/moves/aura_wheel.S) |
| Body Press | 776 | [handler](battle/moves/body_press.S) |
| Burning Jealousy | 807 | [after hit](battle/moves/burning_jealousy/after_hit.S) · [handler](battle/moves/burning_jealousy/handler.S) |
| Ceaseless Edge | 845 | [handler](battle/moves/ceaseless_edge/handler.S) · [messages](battle/moves/ceaseless_edge/messages.S) |
| Charge Move |  | [handler](battle/moves/charge_move.S) |
| Chilly Reception | 881 | [handler](battle/moves/chilly_reception.S) |
| Clangorous Soul | 775 | [handler](battle/moves/clangorous_soul.S) |
| Classification |  | [handler](battle/moves/classification/handler.S) · [routes](battle/moves/classification/routes.S) |
| Consecutive Protection |  | [handler](battle/moves/consecutive_protection/handler.S) · [routes](battle/moves/consecutive_protection/routes.S) |
| Corrosive Gas | 810 | [exclusions](battle/moves/corrosive_gas/exclusions.S) · [handler](battle/moves/corrosive_gas/handler.S) · [sites](battle/moves/corrosive_gas/sites.S) |
| Court Change | 756 | [effects](battle/moves/court_change/effects.S) · [filter](battle/moves/court_change/filter.S) · [handler](battle/moves/court_change/handler.S) · [messages](battle/moves/court_change/messages.S) · [routes](battle/moves/court_change/routes.S) · [swap](battle/moves/court_change/swap.S) |
| Cure Status |  | [handler](battle/moves/cure_status.S) |
| Dire Claw | 827 | [after hit](battle/moves/dire_claw/after_hit.S) · [handler](battle/moves/dire_claw/handler.S) |
| Doodle | 867 | [handler](battle/moves/doodle/handler.S) · [messages](battle/moves/doodle/messages.S) · [routes](battle/moves/doodle/routes.S) |
| Double Shock | 892 | [handler](battle/moves/double_shock/handler.S) · [messages](battle/moves/double_shock/messages.S) · [routes](battle/moves/double_shock/routes.S) |
| Dragon Cheer | 913 | [handler](battle/moves/dragon_cheer/handler.S) · [repeat](battle/moves/dragon_cheer/repeat.S) · [sites](battle/moves/dragon_cheer/sites.S) |
| Dragon Darts | 751 | [registration](battle/moves/dragon_darts/registration.S) · [routes](battle/moves/dragon_darts/routes.S) · [targets](battle/moves/dragon_darts/targets.S) |
| Eerie Spell | 826 | [handler](battle/moves/eerie_spell.S) |
| Expanding Force | 797 | [handler](battle/moves/expanding_force.S) |
| Fickle Beam | 907 | [handler](battle/moves/fickle_beam/handler.S) · [roll](battle/moves/fickle_beam/roll.S) · [routes](battle/moves/fickle_beam/routes.S) · [sequence](battle/moves/fickle_beam/sequence.S) · [sites](battle/moves/fickle_beam/sites.S) |
| Fillet Away | 868 | [handler](battle/moves/fillet_away.S) |
| First Action Power |  | [handler](battle/moves/first_action_power.S) |
| Fishious Rend | 755 | [handler](battle/moves/fishious_rend.S) |
| Glaive Rush | 862 | [handler](battle/moves/glaive_rush/handler.S) · [sites](battle/moves/glaive_rush/sites.S) · [vulnerability](battle/moves/glaive_rush/vulnerability.S) |
| Grassy Glide | 803 | [handler](battle/moves/grassy_glide.S) |
| Hard Press | 912 | [handler](battle/moves/hard_press/handler.S) · [routes](battle/moves/hard_press/routes.S) |
| Hydro Steam | 876 | [handler](battle/moves/hydro_steam.S) |
| Ivy Cudgel | 904 | [handler](battle/moves/ivy_cudgel.S) |
| Jaw Lock | 746 | [after hit](battle/moves/jaw_lock/after_hit.S) · [handler](battle/moves/jaw_lock/handler.S) · [routes](battle/moves/jaw_lock/routes.S) · [trap](battle/moves/jaw_lock/trap.S) |
| Jungle Healing | 816 | [handler](battle/moves/jungle_healing.S) |
| Lash Out | 808 | [handler](battle/moves/lash_out.S) |
| Last Respects | 854 | [handler](battle/moves/last_respects.S) |
| Magic Powder | 750 | [classification](battle/moves/magic_powder/classification.S) · [handler](battle/moves/magic_powder/handler.S) · [routes](battle/moves/magic_powder/routes.S) · [target](battle/moves/magic_powder/target.S) |
| Matcha Gotcha | 902 | [burn](battle/moves/matcha_gotcha/burn.S) · [hit](battle/moves/matcha_gotcha/hit.S) · [sites](battle/moves/matcha_gotcha/sites.S) |
| Metronome Pool |  | [handler](battle/moves/metronome_pool/handler.S) · [routes](battle/moves/metronome_pool/routes.S) |
| Misty Explosion | 802 | [handler](battle/moves/misty_explosion/handler.S) · [sites](battle/moves/misty_explosion/sites.S) |
| Nihil Light | 920 | [handler](battle/moves/nihil_light/handler.S) · [resolution](battle/moves/nihil_light/resolution.S) · [routes](battle/moves/nihil_light/routes.S) |
| No Retreat | 748 | [guard](battle/moves/no_retreat/guard.S) · [handler](battle/moves/no_retreat/handler.S) · [messages](battle/moves/no_retreat/messages.S) · [routes](battle/moves/no_retreat/routes.S) |
| Octolock | 753 | [handler](battle/moves/octolock/handler.S) · [messages](battle/moves/octolock/messages.S) · [routes](battle/moves/octolock/routes.S) · [sites](battle/moves/octolock/sites.S) · [status](battle/moves/octolock/status.S) |
| Order Up | 856 | [handler](battle/moves/order_up.S) |
| Poltergeist | 809 | [handler](battle/moves/poltergeist/handler.S) · [messages](battle/moves/poltergeist/messages.S) · [routes](battle/moves/poltergeist/routes.S) |
| Population Bomb | 860 | [handler](battle/moves/population_bomb/handler.S) · [hits](battle/moves/population_bomb/hits.S) · [sites](battle/moves/population_bomb/sites.S) |
| Post Hit Hazard |  | [handler](battle/moves/post_hit_hazard.S) |
| Protect Moves |  | [handler](battle/moves/protect_moves.S) |
| Psyblade | 875 | [handler](battle/moves/psyblade.S) |
| Pyro Ball | 780 | [handler](battle/moves/pyro_ball.S) |
| Rage Fist | 889 | [after hit](battle/moves/rage_fist/after_hit.S) · [handler](battle/moves/rage_fist/handler.S) · [sites](battle/moves/rage_fist/sites.S) |
| Raging Bull | 873 | [handler](battle/moves/raging_bull.S) |
| Revival Blessing | 863 | [handler](battle/moves/revival_blessing/handler.S) · [messages](battle/moves/revival_blessing/messages.S) · [routes](battle/moves/revival_blessing/routes.S) |
| Rising Voltage | 804 | [handler](battle/moves/rising_voltage.S) |
| Salt Cure | 864 | [and population bomb](battle/moves/salt_cure/and_population_bomb.S) · [damage](battle/moves/salt_cure/damage.S) · [handler](battle/moves/salt_cure/handler.S) · [messages](battle/moves/salt_cure/messages.S) · [routes](battle/moves/salt_cure/routes.S) · [turn check](battle/moves/salt_cure/turn_check.S) |
| Scale Shot | 799 | [handler](battle/moves/scale_shot.S) |
| Selection Restrictions |  | [handler](battle/moves/selection_restrictions.S) |
| Shed Tail | 880 | [handler](battle/moves/shed_tail.S) |
| Shell Side Arm | 801 | [category](battle/moves/shell_side_arm/category.S) · [handler](battle/moves/shell_side_arm/handler.S) · [sites](battle/moves/shell_side_arm/sites.S) |
| Snowscape | 883 | [handler](battle/moves/snowscape.S) |
| Spite |  | [handler](battle/moves/spite/handler.S) · [routes](battle/moves/spite/routes.S) |
| Status Cures |  | [handler](battle/moves/status_cures/handler.S) · [sites](battle/moves/status_cures/sites.S) |
| Steel Roller | 798 | [handler](battle/moves/steel_roller.S) |
| Storm Moves |  | [handler](battle/moves/storm_moves/handler.S) · [routes](battle/moves/storm_moves/routes.S) |
| Stuff Cheeks | 747 | [handler](battle/moves/stuff_cheeks.S) |
| Super Effective Power |  | [handler](battle/moves/super_effective_power.S) |
| Syrup Bomb | 903 | [after hit](battle/moves/syrup_bomb/after_hit.S) · [handler](battle/moves/syrup_bomb/handler.S) · [routes](battle/moves/syrup_bomb/routes.S) · [target](battle/moves/syrup_bomb/target.S) |
| Tar Shot | 749 | [handler](battle/moves/tar_shot/handler.S) · [messages](battle/moves/tar_shot/messages.S) · [routes](battle/moves/tar_shot/routes.S) · [sites](battle/moves/tar_shot/sites.S) · [state](battle/moves/tar_shot/state.S) · [target](battle/moves/tar_shot/target.S) |
| Teatime | 752 | [handler](battle/moves/teatime/handler.S) · [messages](battle/moves/teatime/messages.S) · [routes](battle/moves/teatime/routes.S) |
| Temper Flare | 915 | [handler](battle/moves/temper_flare.S) |
| Terrain Pulse | 805 | [handler](battle/moves/terrain_pulse.S) |
| Tidy Up | 882 | [handler](battle/moves/tidy_up/handler.S) · [messages](battle/moves/tidy_up/messages.S) · [routes](battle/moves/tidy_up/routes.S) |
| Triple Axel | 813 | [handler](battle/moves/triple_axel/handler.S) · [sites](battle/moves/triple_axel/sites.S) |
