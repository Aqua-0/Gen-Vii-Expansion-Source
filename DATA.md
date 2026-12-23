# Where to edit

[Build your mod](BUILD.md) · [JSON fields and ID lists](docs/JSON.md) · [Move and ability code](FEATURES.md)

| Change | Start here |
|---|---|
| Stats, types or abilities | [Personal data](data/species/personal.json) and [form lookup](docs/ids/personal.csv) |
| Move power, accuracy or flags | [Move definitions](data/moves/definitions.json) |
| Learnsets | [Level-up moves](data/moves/level_up.json), [egg moves](data/breeding/egg_moves.json) or the teaching lists in personal data |
| Evolution requirements | [Evolution routes](data/evolution/routes.json) and [method IDs](docs/ids/methods.csv) |
| Mega Stones | [Transformations](data/forms/transformations.json) and [item definitions](data/items/definitions.json) |
| Names, descriptions and messages | [Language files](data/messages/) and [message banks](docs/formats.md#messages) |
| Battle effects | [Moves](battle/moves/), [abilities](battle/abilities/) and [events](battle/events/) |
| Outline thickness | [Outline assembly](executable/models/thin_outlines.S) |
| Refresh, Pelago or Photo Club | [Presentation tables](docs/formats.md#presentation-tables) |

A number such as a017 means the archive at `RomFS/a/0/1/7`. The [archive map](archives/paths.json) links each archive to its editable JSON. A change in one file can affect multiple archives.

## Bag icons

Look up the item in the [icon manifest](data/item_icons/manifest.csv). Replace its PNG at the same path. Keep transparency around the sprite. The builder centers the art on a 32×32 canvas. The optional max_side limits the longer dimension. Source hashes identify the supplied artwork and do not block edits.

## Pokémon media

Use the [media list](data/pokemon_media/manifest.csv) to find the species and form. Keep the filename and image size.

* [Party icons](data/pokemon_media/icons/) and [Pelago icons](data/pokemon_media/pelago/) are separate 64×32 PNGs.
* [Normal](data/pokemon_media/portraits/) and [shiny](data/pokemon_media/shiny/) healing portraits are 128×128 PNGs. Center the artwork within about 86×86 pixels to match the other portraits.
* [Cries](data/pokemon_media/cries/) are 16 kHz mono signed 16-bit PCM WAV files. A single recording can be shared by several forms. Leave the DSP metadata alone when replacing a WAV.

## Move animations

Look up the move in the [sequence index](data/sequences/index.csv). The filename is the archive member number. A move can have several sequences. Edit the matching JSON in [data/sequences](data/sequences/) or use Sequence Studio. The build compiles the JSON directly. See the [command list](docs/ids/commands.csv) and [sequence fields](docs/formats.md#animation-and-sound).

To export the added sequences as a separate Sequence Studio library, run `python -m tools.sequences --library moves.zip` from the project folder. On Windows substitute `.venv\Scripts\python.exe` for `python`. Pick a new ZIP name each time.

## Models

Use the [full group list](data/models/groups.csv) to find species, gender and form. Each group has nine native PC bundles. Edit the files in the Models repository. For an existing retail species, mirror its path under `models/overrides` to replace just one bundle. See [model file names](models/MODELS.md). Build with `--scope complete`.

## Art and tools

The [item manifest](data/item_icons/manifest.csv) records [Smogon](https://github.com/smogon/sprites#readme) and [expansion](https://github.com/TheSomewhatUnknownGuy/PokemonUSUMExpansion) artwork. [Portrait sources](data/pokemon_media/home_sources.csv) identify the HOME renders from [PokéAPI](https://github.com/PokeAPI/sprites). The move sequence tools use the Sequence Studio codec and command reference.
