# Presentation, media and build JSON

[Gameplay and ID tables](JSON.md) · [Packing code](../archives/resources.py) · [Build instructions](../BUILD.md)

## Messages

Each file under [data/messages](../data/messages/) maps a bank number to align and changes. Each changed line has `[text, flags]`. Both bank and line keys are decimal strings. The line number often matches an ID in a name bank. Retain control characters, line flags and the existing alignment mode. Append at the current length without gaps. True aligns each encrypted line to four bytes, false aligns the section end.

| English bank | Contents |
|---|---|
| 13, 15, 16, 17 | Battle announcements, messages and status text. Use the actual strings to identify the event |
| 39, 40, 41, 42 | Item descriptions, singular names, plural names and formatted names |
| 60 | Species names |
| 101, 102 | Ability names and descriptions |
| 112 | Retail type names used by the reference generator |
| 117, 118 | Move descriptions and names |

Archive IDs a030–a037 correspond in order to Japanese kana, Japanese kanji, English, French, Italian, German, Spanish and Korean. Use each locale's own bank edits.

## Presentation tables

A single integer in a motion or Refresh row copies that zero-based retail row. A literal array writes a complete record. Preserve raw slots where the game meaning is unknown. All offsets below start at zero.

| File | Shape and interpretation |
|---|---|
| [battle/motion_routes](../data/battle/motion_routes.json) | index holds 1,026 u16 route offsets. routes has 1,360 entries, each a retail reference or 18 raw bytes. models has 1,217 entries, each a reference or 16 u32 words. Preserve float bit patterns such as 1065353216 for 1.0. The third bank is copied |
| [refresh/home](../data/refresh/home.json) | Keys 0, 6 and 9 identify archive members. Literal rows contain 90, 13 and 63 signed 16-bit numbers respectively. The first two identify species and form on added rows. Member 0 carries motion data, 6 has auxiliary settings and 9 contains cameras. Remaining values are raw indexed parameters |
| [refresh/nonhome_cameras](../data/refresh/nonhome_cameras.json) | Optional member 9 in the same layout. The builder reads home.json |
| [pelago/icon_routes](../data/pelago/icon_routes.json) | Four u32 values. Positions 0 and 2 carry packed keys with species in low 16 bits and form in high 16 bits. Positions 1 and 3 are raw selectors 0 and 1 in the standard pairs. Example 66560 = 1024 + 65536 |
| [photo/motion_bounds](../data/photo/motion_bounds.json) | Each appended member contains 27 motion boxes of six float32 coordinates in minimum XYZ then maximum XYZ order |
| [photo/species](../data/photo/species.json) | Six u16 words per appended row. Species ID followed by five raw Photo Club parameters |
| [assets/counts](../data/assets/counts.json) | Final member totals for 061 items, 062 icons, 073 sound, 088 sequences, 244 portraits and 257 Pelago icons. Preserve leading zeros in keys |

## Animation and sound

* [sequences](../data/sequences/index.csv) maps archive member to move ID and frame count. Each JSON has Metadata.Game set to USUM, a display Name and Description, then Data groups. GrpNo identifies the group. GroupOptions carries shared Option0 and Option1 values where present. Commands run on the frame timeline using Name, StartFrame, EndFrame and Parameters. Equal frame numbers denote an instantaneous command. A file number belongs to its own command's sound, model or particle resources. For instance, Salt Cure's residual member 1246 plays sounds 104 and 108 on frame 18.
* [USUMCommandReference](../tools/sequence_codec/USUMCommandReference.json) defines game and commandInfo. Keep commandID as the original four hex characters. commandNames and paramNames include aliases. totalParamBytes gives the payload size. paramList gives parameter order, types and defaults where available. multipleFrames indicates timeline support. See the [command list](ids/commands.csv). Validate edited sequences with `python3 -m tools.sequences`.
* [pokemon_media/sequence](../data/pokemon_media/sequence.json) defines the shared cry sequence. label is the CSEQ label and commands is a byte stream, not an array of cry IDs. Use the [media manifest](../data/pokemon_media/manifest.csv) to find each WAV.
* [pokemon_media/dsp](../data/pokemon_media/dsp/) stores reconstruction metadata per cry. pcm_sha256 identifies unchanged samples. coefficients holds the eight signed predictor pairs. predictor_scale is hex with one byte per 14 samples. Its high nibble selects the predictor and its low nibble the shift. special maps zero-based sample positions to exact nibbles for clipping or padding. Edit the WAV and let the encoder handle changed audio.

## Build configuration

| File | Numbers and identifiers |
|---|---|
| [archives/paths](../archives/paths.json) | Maps aXYZ to a file under data. XYZ gives the three RomFS path digits. identity and assets select the mapping and member counts |
| [link/plan](../link/plan.json) | Ordered code and battle patch units. Each path identifies a source stem. Preserve order. The when value thin selects the thin-outline build.|
| [target](../profiles/um10/target.json) in each profile | title is a hexadecimal 3DS title ID. bases supplies unit link addresses. tables gives executable table offsets. relocations is the expected write count. base_profile selects the base game for an update and alias redirects a short profile name |
| [checks](../profiles/um10/checks.json) in each profile | Keys are game paths. Edition keys hold input SHA-256 digests, home_sha and original are optional comparison values for the default and original outline builds |
| [Bag](../modules/bag/layout.json) and [Battle](../profiles/um10/battle/layout.json) layouts | format and profile_id identify the layout. target selects the CRO. growth is bytes added, fill_byte is the hex padding value and hash_mode identifies hash block handling. expected contains input size, module name, hash, segment table offset and counts. Segment tuples give offset, byte size and type ID, with 0 code, 1 read-only data, 2 data and 3 BSS. Import, export and relocation counts are entry counts |
