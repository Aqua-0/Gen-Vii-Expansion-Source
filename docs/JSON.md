# Editing the expansion

[Build instructions](../BUILD.md) · [Archive mapping](../archives/paths.json) · [Media workflow](../DATA.md) · [Presentation and build JSON](formats.md)

## Look up a number

| If you have | Use |
|---|---|
| A national species number | [species](ids/species.csv) |
| A form or an index in personal, level-up, evolution or transformation data | [personal rows and abilities](ids/personal.csv) · [model groups](../data/models/groups.csv) |
| A move or ability slot | [moves](ids/moves.csv) · [abilities](ids/abilities.csv) · [types](ids/types.csv) |
| A move effect, flag or packed field | [resolved moves](ids/move_fields.csv) · [values with examples](ids/move_values.csv) · [bit masks](ids/move_bits.csv) |
| A TM or tutor slot | [slot, move, byte and bit](ids/teaching.csv) |
| An evolution or Mega | [evolution methods](ids/methods.csv) · [all routes](ids/evolutions.csv) · [transformations](ids/transformations.csv) |
| An item or effect byte | [items](ids/items.csv) · [resolved parameters and raw Bag values](ids/item_fields.csv) |
| A sequence or command | [sequence members](../data/sequences/index.csv) · [command parameters](ids/commands.csv) |

These CSVs are references. Edit the JSON under [data](../data/) to change the game. The name tables include placeholder entries and ID zero. A slot with a name does not guarantee working battle logic. Regenerate the resolved tables from the repository root with `python -m tools.id_lists game`. The generator combines the retail English banks with this project's edits. The methods glossary is maintained separately. On Windows use `.venv\Scripts\python.exe` in place of `python`. Unresolved parameters are labeled raw.

## Make an edit

Most gameplay tables have a final row count and a sparse map of target IDs. Keys are decimal strings. A missing field inherits its mapped retail value. An array replaces the whole previous array. New rows with no retail source need all fields. The packer uses little-endian integers. Byte offsets and bit numbers start at zero. A u8 ranges from 0 to 255, an i8 from −128 to 127 and a u16 from 0 to 65535.

For example, to change Salt Cure's power, edit only `changes["864"].power` in [definitions](../data/moves/definitions.json). Keep the other keys. The move's 458 is its battle effect ID. Its initial animation is member 1244, and residual damage uses effect 445 plus 801 to reach member 1246. These are separate tables.

To preview the resulting values without replacing the reference lists, run `python -m tools.id_lists game --out out/preview` with an Ultra Moon 1.0 dump. Rebuild the mod to apply your edits.

## Species and forms

[personal.json](../data/species/personal.json) uses 84-byte records. [retail_indices.json](../data/species/retail_indices.json) maps target index to original row or null. The latter means there is no row to inherit. Species 1–1025 use their species ID for the base row. Alternate rows start at 1026. For a species with a nonzero form_index and separate stats, local form n ≥ 1 normally uses form_index + n − 1. For example, Charizard is 6 and its two Mega rows are 1027 and 1028. Some cosmetic forms share stats. Model group offsets can also include gender differences.

| Bytes | JSON | Meaning |
|---|---|---|
| 0–5 | hp, attack, defense, speed, sp_attack, sp_defense | Base stats in storage order |
| 6–7 | type1, type2 | Type IDs. Repeat the type for a single type |
| 8–9 | catch_rate, evolution_stage | Catch rate and raw stage field. Preserve stage when editing evolution routes |
| 10–11 | ev_yield | Six two-bit fields in base stat order. Mask 3 shifted by twice the stat index. Keep higher flags |
| 12–17 | item1, item2, item3 | Wild held item IDs in common, rare and third slots. Zero means none |
| 18 | gender | Female threshold. 0 male only, 31/63/127/191/225 common ratios, 254 female only, 255 genderless |
| 19–21 | hatch_cycles, friendship, growth | Egg cycles, base friendship, experience curve |
| 22–23 | egg_group1, egg_group2 | Egg group IDs |
| 24–26 | ability1, ability2, hidden_ability | Write full IDs 0–511. Only use defined slots. The packer handles their ninth bits |
| 27 | escape_rate | Raw escape parameter |
| 28–32 | form_index, sprite_index, form_count | First alternate personal row, separate sprite index and total forms including base |
| 33 | color | Low six bits give color. Preserve upper form flags |
| 34–39 | base_exp, height, weight | Experience yield, centimeters, tenths of a kilogram |
| 40–82 | tm, special_tutor, bp_tutor, other_fields_40_82 | Lists of move IDs. Other fields map absolute byte offsets to remaining bits |
| 83 | extra_flags | Bits 3–7 only. Bits 0, 1, 2 hold ability1, ability2 and hidden_ability high bits respectively |

Growth IDs in order from 0 are medium fast, erratic, fluctuating, medium slow, fast and slow. Color IDs from 0 are red, blue, yellow, green, black, brown, purple, gray, white and pink. Egg groups from 1 are Monster, Water 1, Bug, Flying, Field, Fairy, Grass, Human-Like, Water 3, Mineral, Amorphous, Water 2, Ditto, Dragon and Undiscovered.

## Learning, breeding and evolving

* [teaching.json](../data/moves/teaching.json) defines compatibility bit order. Index 0 of tm is TM01. Group start bytes are 40, 56 and 60 for tm, special_tutor and bp_tutor. Do not reorder the slots when changing just one species.
* [level_up.json](../data/moves/level_up.json) uses ordered move_level pairs `[move ID, level]` of two u16s. For Meltan, `[84,1]` teaches Thunder Shock at level 1. Level 0 marks a move learned on evolution. The packer adds the terminator.
* [egg_moves.json](../data/breeding/egg_moves.json) uses its own row numbering. reference identifies the alternate egg table row where applicable. moves lists u16 move IDs. The packer derives the length. Rows 808–1025 are new and rows ≥1026 inherit retail row i − 218.
* [families.json](../data/breeding/families.json) maps a species to its family base species ID. Melmetal 809 uses 808.
* [routes.json](../data/evolution/routes.json) accepts up to eight `[method, argument, destination species, form, level]` routes per personal index. First three numbers are u16 and the last two are u8. 255 leaves form selection to the game, 0 explicitly selects base form. Example `[4,0,2,255,16]` evolves Bulbasaur to Ivysaur at 16. Use the [methods list](ids/methods.csv) for the argument domain.
* [transformations.json](../data/forms/transformations.json) accepts two u16 quartets per personal index. `[form, method, argument, reserved]` uses method 1 for a held Mega Stone and 2 for Rayquaza's special case. Charizard's `[1,1,660,0]` selects form 1 with Charizardite X. Keep the last word unchanged. Empty slots in either route table are padded automatically.

## Move definitions

[definitions.json](../data/moves/definitions.json) stores 40 bytes per move. Fields are unsigned bytes unless specified.

| Offset | Field | Interpretation |
|---|---|---|
| 0–2 | type, quality, category | Type ID, effect class below, then 0 status / 1 physical / 2 special |
| 3–6 | power, accuracy, pp, priority | Base power, accuracy percent (101 often bypasses the roll), base PP, signed priority |
| 7 | hit_min, hit_max | Low and high nibbles, 0–15 each. Leave 0/0 for ordinary hits |
| 8–12 | inflict, inflict_chance, inflict_count, turn_min | u16 ailment ID, percent, duration mode, lower duration |
| 13–15 | turn_max, crit_stage, flinch | Upper duration, critical stage increase, flinch percentage |
| 16–17 | effect_sequence | u16 battle behavior selector. Find moves sharing a value in move_values.csv before reusing it |
| 18–19 | recoil, self_heal | Signed percentages. Take Down uses −25 recoil, Absorb uses +50 drain and Recover uses 50 self-heal |
| 20 | target | Target selection ID below |
| 21–29 | stat1–3, stages1–3, chance1–3 | Pair matching suffixes. Stat ID, signed stage change, percent. Zero chances can depend on the handler |
| 30–31 | field30 | u16 Z-Move ID |
| 32–35 | field32 | u32. From least significant byte to highest, Z power, Z effect, Refresh condition and Refresh chance. Extract byte i with (value >> (8*i)) & 255 |
| 36–39 | flags | u32 bit mask. Combine independent masks with OR. Preserve unfamiliar bits |

**Quality** uses 0 damage, 1 ailment, 2 stat change, 3 healing, 4 damage plus ailment, 5 ailment plus stat change, 6 damage plus target stats, 7 damage plus user stats, 8 drain, 9 one-hit KO, 10 field, 11 one side, 12 force switch and 13 special.

**Targets** use 0 selectable other, 1 ally or self, 2 ally, 3 opponent, 4 adjacent others, 5 adjacent foes, 6 allied team, 7 self, 8 everyone, 9 random foe, 10 field, 11 opposing side, 12 own side and 13 special targeting.

**Stats** use 0 none, 1 Attack, 2 Defense, 3 Special Attack, 4 Special Defense, 5 Speed, 6 accuracy, 7 evasion and 8 all five combat stats.

**Inflict** values in this build include 0 none, 1 paralysis, 2 sleep, 3 freeze, 4 burn, 5 poison, 6 confusion, 7 attraction, 8 binding, 9 nightmare, 12 torment, 13 disable, 14 yawn, 15 heal block, 17 identification, 18 Leech Seed, 19 embargo, 20 Perish Song, 21 Ingrain, 24 sound restriction and 65535 special handling. Duration modes are 0 none, 1 persistent, 2 turn-limited, 3 until switch and 4 turn-limited trapping. Refresh conditions are 0 none, 1 disheveled, 2 mud, 3 dust and 4 dry.

**Flag bits** in order from bit 0 through 16 denote contact, charging, recharge, Protect interaction, reflection, Snatch, Mirror Move, punching, sound, Gravity restriction, thawing, long range, healing, bypass Substitute, Sky Battle restriction, ally animation and dance. Bit 26 is used for wind moves here. Check [actual masks](ids/move_bits.csv) before importing editor-specific extensions.

## Items

[Item definitions](../data/items/definitions.json) use a u16 price in units of ten and 34 unsigned bytes in parameters. Array index p0 corresponds to record byte 2. To store a signed −1 in a raw byte write 255. Copy a similar item's complete parameter array before changing a single position. [Resolved rows](ids/item_fields.csv) use the same p numbers.

| Array positions | Meaning |
|---|---|
| 0, 1 | Held effect ID and argument |
| 2–5 | Natural Gift effect, Fling effect, Fling power, Natural Gift power |
| 6–7 | Packed word p6 + 256 × p7. Bits 0–4 Natural Gift type, 5–6 raw switches, 7–10 field pocket, 11–15 battle pocket |
| 8–13 | Field action, battle action, raw flag, classification, consumption flags, sort order |
| 14 | Status cure mask |
| 15–18 | Revive/level/evolution flags and Attack boost, Defense and Sp. Attack, Sp. Defense and Speed, accuracy and critical/PP flags |
| 19 | Bits 0–7 enable one PP restore, all PP restore, HP restore, HP EV, Attack EV, Defense EV, Speed EV and Sp. Attack EV |
| 20 | Bits 0–4 enable Sp. Defense EV, EV above 100 and three friendship bands. Preserve upper bits |
| 21–26 | Signed EV changes in HP, Attack, Defense, Speed, Sp. Attack, Sp. Defense order |
| 27–28 | HP healing code and PP gain |
| 29–31 | Signed friendship changes for low, medium and high friendship |
| 32–33 | Raw trailing bytes |

[battle_bag.json](../data/items/battle_bag.json) and [field_bag.json](../data/items/field_bag.json) each append 64 values. Array index 0 maps to slot 960, 63 to 1023. Battle masks include 1 balls, 2 boosts, 4 HP healing, 8 status healing and 16 for certain Rotom items. Field entries are raw 4-bit codes packed low nibble first by the builder. Compare a matching item in the raw table before editing. These arrays and the packed item word are separate. Icon archive indices also differ from item IDs. Use the [icon manifest](../data/item_icons/manifest.csv).
