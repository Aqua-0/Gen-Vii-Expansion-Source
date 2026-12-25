# Make an Ultra Sun or Ultra Moon mod

To browse the code, open [Moves and abilities](FEATURES.md). To change stats, moves, items or evolutions, start with the [editing guide and ID lists](docs/JSON.md). You only need the tools below when you want to build your mod.

## 1. Get the files

Download the Source template and open the folder containing `build.py`. For a full build, download **Gen Vii Expansion Models** too. Put its contents inside `models` so you can see `models/index.bin` beside the numbered folders. If you cloned with Git, `git submodule update --init models` gets the same files when the two repositories are hosted side by side under their configured names.

Make a folder called `game` beside `build.py`. Copy your own clean, extracted game into it. Use the decompressed executable. The builder also accepts `.code.bin` with the leading dot.

```text
build.py
game/
    ExeFS/
        code.bin
    RomFS/
        Battle.cro
        Bag.cro
        a/
        ...the rest of RomFS
models/
    index.bin
    groups.csv
    ...numbered folders
```

Keep your game files separate from your edits. Edit the files under `data`, `battle` or `models`. The builder reads from `game` and writes to a new folder.

## 2. Install the tools

Use 64-bit Python 3.11 or newer, Pillow and the GNU ARM assembler and linker. Open a terminal in the folder containing `build.py`.

**Windows** — Install Python with the Python launcher and install devkitARM through devkitPro. Make sure the devkitARM bin folder is on PATH. Open PowerShell in the project folder and run these commands.

```powershell
py -3 -m venv .venv
.venv\Scripts\python.exe -m pip install -r requirements.txt
arm-none-eabi-as --version
arm-none-eabi-ld --version
```

If PowerShell cannot find the last two commands, add the folder containing `arm-none-eabi-as.exe` and `arm-none-eabi-ld.exe` to your user PATH and reopen PowerShell.

**Linux** — On Debian or Ubuntu, install the packages below. On other distributions use the matching Python and ARM bare-metal binutils packages.

```sh
sudo apt install python3 python3-venv binutils-arm-none-eabi
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
```

## 3. Build your mod

Pick the profile that matches the game you will play. Use the same profile for each rebuild.

| Game | Base game | Update 1.2 |
|---|---|---|
| Ultra Moon | um10 | um12 |
| Ultra Sun | us10 | us12 |

For Ultra Moon 1.0 on Windows, run

```powershell
.venv\Scripts\python.exe build.py game --profile um10 --scope complete --output out/my-mod
```

On Linux, run

```sh
python build.py game --profile um10 --scope complete --output out/my-mod
```

For **1.2**, keep the base game in `game` for the data archives and models. Extract the matching update to `update` with its decompressed executable in `ExeFS/code.bin` and its CRO files in `RomFS`. Install the same update on the system you play on.

Select `um12` or `us12`. The builder looks for `RomFS` beside the update's `ExeFS` folder. You can also specify it directly with `--update-romfs`, as in this Ultra Sun 1.2 example on Windows.

```powershell
.venv\Scripts\python.exe build.py game --profile us12 --update-code update/ExeFS/code.bin --update-romfs update/RomFS --scope complete --output out/my-sun-mod
```

The first complete build can take a while. It compresses added models and saves a cache under `build/model-cache`. Later builds reuse unchanged bundles. Keep several GB of free space. If the model files live elsewhere, add `--expansion-models "folder containing index.bin"` with your folder name.

When the build finishes, open the output folder. Copy its `luma` folder to the root of your SD card and enable game patching in Luma3DS. Keep a backup of any existing mod for that title. Share the mod output separately from your game dump.

## 4. Try a small edit

Open [move definitions](data/moves/definitions.json), find `"864"` under `changes`, and change Salt Cure's `"power"` from 40 to 50. Save the file. Run the build again with `--scope garcs --output out/power-test`. Copy the resulting files over your complete mod. The move's description is a separate [message entry](docs/formats.md#messages).

Use a new output folder each time. You can keep two versions to compare them. For a regular mod you do not need to edit hashes or rebuild the reference lists.

| Scope | What it builds |
|---|---|
| complete | Everything including models. Start here for a playable expansion |
| all | Everything except models. Useful if the models are already installed |
| garcs | Game data, text, icons, audio and sequences |
| battle | Battle.cro, including most battle mechanics |
| code | code.bin, including outlines |
| pair | code.bin and Battle.cro. Default if you omit the scope |
| modules | Bag, photo and storage modules |

Add `--original-outlines` to keep the game's outline width. Leave off `--output` for a dry run. The optional `--check` compares standard non-model outputs to the unedited template and is expected to fail after you make changes.

## Common problems

* **Expected clean file** — Check your game version, the profile and whether your dump already contains a mod. For 1.2, check the update is for the same game.
* **Missing model bundle** — Check for a second folder nested under models. The index and numbered folders must be at the same level.
* **File not found on Linux** — Match the capital letters in ExeFS and RomFS.
* **No module named PIL** — Install requirements with the same Python you use to build.
* **Use a fresh output directory** — Change the last folder name, for example to `out/my-mod-2`.
