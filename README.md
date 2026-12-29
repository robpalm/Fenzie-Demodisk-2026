# Fenzie-Demodisk-2026

**The Amiga years, 1987–1988 — restored and collected in 2026.**

I'm Fenzie, formerly known as Mr Magoo. This collection brings together the
Amiga productions I worked on as a member of The Young Ones, The Outrunners
and Defjam. Nearly four decades later, the surviving binaries are once again
buildable and playable, with readable Motorola 68000 assembly and recovered
assets. The result is a bootable Amiga hardfile and a collection of separate
source repositories.

## The Collection

| No. | Date | Production | Group | Editions |
| --- | --- | --- | --- | --- |
| 01 | 21 Sep 1987 | [The Mighty Copperlist](https://github.com/robpalm/TYO-MightyCopperlist) | The Young Ones | Refined |
| 02 | 26 Dec 1987 | [Test The Sprite](https://github.com/robpalm/Outrunners-TestTheSprite) | The Outrunners | Refined, DC |
| 03 | 28 Feb 1988 | [Star Ways Intro](https://github.com/robpalm/TYO-CrStarWays) | The Young Ones | Refined |
| 04 | 5 Mar 1988 | [Joe Blade Intro](https://github.com/robpalm/TYO-CrJoeBlade) | The Young Ones | Refined |
| 05 | By Mar 1988 | [Music Mix I](https://github.com/robpalm/TYO-MusicMix1) | The Young Ones | Refined |
| 06 | 19 Mar 1988 | [Vampire's Empire Intro](https://github.com/robpalm/TYO-TrVampiresEmpire) | The Young Ones | Refined, DC |
| 07 | Spring 1988 | [Reaktionstest](https://github.com/robpalm/TYO-Reaktionstest) | The Young Ones | Refined, DC |
| 08 | 14 May 1988 | [Whittaker Music-Mix](https://github.com/robpalm/Defjam-WhittakerMusicMix) | Defjam & The Young Ones | Refined |
| 09 | 15 May 1988 | [Arvika Demo 1](https://github.com/robpalm/TYO-Arvika-Demo1) | The Young Ones | Refined, DC |
| 10 | 15 May 1988 | [Arvika Demo 2](https://github.com/robpalm/TYO-Arvika-Demo2) | The Young Ones | Refined, DC |
| 11 | July 1988 | [Defjam Intro](https://github.com/robpalm/Defjam-Intro) | Defjam | Refined, DC |
| 12 | By 3 Nov 1988 | [Megademo v1.0 Intro](https://github.com/robpalm/Defjam-RSI-MegademoIntro) | Defjam / RSI | Refined |
| 13 | By 3 Nov 1988 | [Megademo No. 1 (v0.8)](https://github.com/robpalm/Defjam-RSI-Megademo) | Defjam / RSI | Refined, DC |

**13 productions, 20 playable editions, including seven Director's Cuts (DC).**
These are the menu's working chronological order, not claims about exact
development or first-release dates. Music Mix I's exact March date and
Reaktionstest's release date remain unknown. I remember writing Defjam Intro
in July 1988; the earliest dated matching release found is 27 July. The two
Megademo entries are distinct preserved productions, both found on the
compilation dated 3 November; their precise release order is unknown.

### Copy parties

- **18–21 Dec 1987:** [Triad & Fairlight Copy Party](https://demozoo.org/parties/264/),
  Huddinge, Stockholm. I most likely worked on Test The Sprite there, but its
  scrolltext is dated 26 December, after the party.
- **13–15 May 1988:** [Vortex 42 Computer Meeting](https://demozoo.org/parties/29/),
  Arvika. The two Arvika party demos and the Whittaker Music-Mix are associated
  with this meeting. The music mix had been made with Il Scuro during Easter.
- **3–6 Nov 1988:** [Helloween Party](https://demozoo.org/parties/1497/),
  Alvesta. I recall working on the Megademo before or during this party, and
  an Outrunners member asking me about the sword and logo. The surviving
  compilation is dated 3 November; a competition entry is not established.

## From Binary to Source Code

I no longer had the original source code or even copies of the binaries.
I rediscovered the surviving productions through [Demozoo](https://demozoo.org/)
and other demoscene archives, often on old compilation disks preserved by
others. Those recovered executables, disk images and my own recollections
became the starting point. I worked through the restoration with assistance
from ChatGPT, combining reverse engineering, original Amiga hardware
knowledge and emulator-based verification.

1. **Preserve the originals.** Keep the exact original executables and
   disk archives intact, with byte counts, checksums and provenance.
2. **Recover the payload.** Decode disk archives, identify Amiga HUNK
   executables or raw-disk loaders, and analyse their compression layers.
   SABB/ByteKiller, Tetragon, PowerPacker-style and B2 byte-run streams
   required different unpackers. Where possible, check the decoded bytes
   against emulator memory at the original loader handoff.
3. **Reconstruct the program.** Use IRA disassembly, 68000 instruction and
   memory maps, and runtime tracing to distinguish code, tables, data and
   hardware state. Give routines and data meaningful labels and comments.
4. **Recover the assets.** Separate bitmaps, fonts, sprites, scrolltexts,
   Copper programs, animation tables, tracker data and PCM samples as
   appropriate. Provide readable text and image previews where available.
   Some original music drivers remain preserved, audited binary replay
   banks; they were not replaced with newly composed music or rewritten
   from scratch.
5. **Build from source.** Assemble with vasm and link with vlink to create
   normal relocatable AmigaDOS HUNK executables, with resource packs for
   the larger music collections and Megademo. Each project has its own
   build and emulator launch configurations.
6. **Verify the result.** Compare original and restored effects, animation
   cadence, screenshots, audio where applicable, and clean return to DOS.
   Record the evidence and use regression tests to protect the recovered
   assets, arithmetic and compatibility fixes.

A verified archival reconstruction may reproduce the unpacked original
byte for byte; the maintained source deliberately need not. The original
binaries are never overwritten by the Refined builds.

The typical project layout separates `original/` (preserved archives),
`src/` (maintained assembler), `assets/` (recovered binary data, editable
scrolltext and previews), `analysis/` (provenance, maps and verification)
and `tools/` (unpacking, asset preparation and validation). `demo.json`
holds project metadata and `.vscode/` integrates the build and launch tasks.

## Refined: Making the Originals Work Again

The Refined editions on `main` preserve the look, motion, techniques and
character of the original productions as closely as practical. They are
still native 68000 programs using the Amiga custom chips, not modern PC
reimplementations.

Typical changes across the projects:

- Replace hardcoded addresses with relocatable symbols, including both
  words of Copper, Blitter, sprite and audio DMA pointers.
- Let AmigaDOS allocate HUNK sections and allocate working buffers
  dynamically where needed. Keep DMA-visible data in Chip RAM and CPU-only
  code, tables and state outside it when possible.
- Open system libraries and devices dynamically instead of assuming
  fixed library bases. Take ownership of the Blitter and reserve audio
  channels where the original effect requires them.
- Use controlled PAL raster/VBlank timing, rather than unsafe interrupt
  replacement or borrowed CIA timer state. Restore the previous View,
  Copper, DMA, interrupt and audio state before releasing memory.
- Fix inherited register assumptions, out-of-bounds writes, sprite
  coordinate overflow, display glitches and replay timing problems.
- Keep the original artwork, text and sound data where practical; any
  intentional exceptions, such as Mighty Copperlist's updated artwork
  and audio, are documented in the individual repositories.

These changes have an important practical benefit: demos can be loaded
from the same AmigaDOS hardfile, exited and unloaded, in any order, instead
of assuming a freshly booted machine and a particular RAM layout.

## Director's Cut: Revisiting the Effects

A separate `feature/directors-cut` branch is available for seven productions.
This is how I might refine those effects today, with more time and
experience, while keeping their original design, artwork and audiovisual
identity. The original binaries and Refined versions remain available.

The emphasis is on smoother movement rather than faster animation:
fractional coordinates, full nine-bit sprite positions, interpolated
trajectories and better raster scheduling. Small visual adjustments make
colours, typography and transitions more coherent without replacing the
historical effects or abandoning the limitations of a real Amiga.

## The Productions in More Detail

### 01. The Mighty Copperlist (1987)

A rainbow-coloured TYO shape moves across a full-screen display while a
PCM sample loops. Much of the animation is achieved by the Copper changing
colour registers in synchronisation with the beam.
**Special restoration:** replaced the original fixed graphics.library
Copper-list pointer with the dynamically opened library's actual list,
and made buffer allocation and shutdown safe. Refined intentionally has
updated title artwork and audio, while the 1987 executable remains intact.

### 02. Test The Sprite (1987)

Two independently animated Fenzie and Outrunners titles, a sprite starfield,
coloured scroller and four-channel SoundTracker music. Vertical sprite
multiplexing draws more letters than the eight hardware sprites would
otherwise permit. **Special restoration:** decoded and verified the B2
packed payload and reconstructed a byte-identical archival reference before
building the relocatable version.
**Director's Cut:** the Outrunners letters sweep wider and slower, using
the full nine-bit horizontal sprite coordinate, with one-pixel positioning
and a 160-field cycle instead of 60.

### 03. Star Ways Intro (1988)

A compact demonstration of Copper colour gradients and a Blitter-driven
32×28 two-plane scroller. The font is shared with Joe Blade.
**Special restoration:** two packing layers and a large recovered memory
image had to be analysed to isolate the actual intro. Full overscan exposed
a historical scroll-buffer wrap; the row stride and Blitter modulos were
corrected with a zero guard word, retaining the original four-pixel-per-frame
motion and display window without a hard clipping edge.

### 04. Joe Blade Intro (1988)

The TYO logo appears through a randomized dissolve; two repeating Copper
gradients colour the bitmap while a two-plane Blitter scroller and
SoundTracker music run below. **Special restoration:** recover the SABB
payload, replace the system CIA-based random sequence with a private LFSR
and restore safe audio and display ownership. The same row-guard correction
as Star Ways eliminates left-edge ghosting under Full overscan.

### 05. Music Mix I (1988)

Eight selectable music performances in a function-key menu, with a
splash screen, rippling Copper logo and large coloured scroller.
**Special restoration:** this was a custom-loader disk rather than a normal
DOS executable. A hardcoded graphics.library base caused a Guru during the
transition from splash to menu. The replay drivers had different memory
assumptions; six were recovered as assembly and F1/F3 retain their audited,
relocated original replay code. Copper fetch alignment, unused sprite DMA
and the initialized bitmap tail were fixed. A resource pack allows all
eight selections to run from the demodisk.

### 06. Vampire's Empire Intro (1988)

A dissolving TYO logo with Copper gradients, eight hardware sprites
forming T.Y.O-88 and a wavy Blitter scroller. Per-raster-line BPLCON1
changes produce the wave; commands embedded in the text control speed and
wave shape. **Special restoration:** preserve these commands, relocate the
SABB image and the music replay, and remove unsafe legacy system interactions.
**Director's Cut:** calmer and smoother sprite trajectories, a deep-blue
outline drawn from the scroll palette, slower interpolated waves, a slightly
slower scroller and additional spacing between letters.

### 07. Reaktionstest (1988)

A 17-frame rotating golden logo and looping PCM sample introduce a
playable ten-trial reaction test, with a growing bar and an average score.
The score measures drawing iterations rather than calibrated milliseconds.
**Special restoration:** an outer PowerPacker-style loader and two further
graphics streams had to be recovered. The original scoring coordinates
were preserved by opening Topaz 8 explicitly so three-digit scores fit
inside the boxes. Right-click exits directly to DOS at any stage of the test,
including the results screen; left-click there returns to the title.
**Director's Cut:** count PAL field wraps and the raster position at the
click for a nominal millisecond reading, while the 50 Hz bar growth matches
the measured original duration of about 400 ms. Timeouts are marked
separately and omitted from the average. Both
editions now stop the display after the allocated 256 game-plane rows,
removing stray pixels below the board in Full overscan.

### 08. Whittaker Music-Mix (1988)

Made with Il Scuro, with two illustrated title screens, a mouse-controlled
menu of 25 themes and a cylindrical Copper/Blitter scroller. Seven replay
banks support the different music drivers; once the menu appears, all
themes are resident in memory. **Special restoration:** recover the raw
disk sectors and reuse one dynamically allocated Chip RAM arena across
screens and music. Three replay-specific faults required separate repairs:
a rebased sample-directory pointer, reinitialised absolute sample pointers
and a dedicated waveform scratch buffer. All 25 selections were checked
individually; right-click returns to DOS.

### 09. Arvika Demo 1 (1988)

The display pans over a 640×512 three-plane illustration without copying
the entire picture. Bitplane pointers and fine scroll move the window,
while multiplexed sprite columns weave independently and the Copper
changes the playfield palette. A PCM recording loops through Paula.
**Special restoration:** verify the SABB payload, reconstruct the DMA
pointers and panning schedule, and restore the original loop safely.
**Director's Cut:** half-speed pan and sprite movement, with intermediate
positions still updated at 50 Hz, so both effects move more smoothly.

### 10. Arvika Demo 2 (1988)

A Copper-generated rotating TYO logo on a shaded, tube-like background,
a proportional three-plane Blitter scroller and SoundTracker music.
Rather than transform every pixel, a generated Copperlist varies the
source lines, horizontal fine scroll and colours.
**Special restoration:** a latent 1988 replay problem surfaced when
launching from DOS instead of floppy. Copperline developer LinuxJedi
helped identify that a Blitter interrupt could double-count a VBlank,
making the music about 20% too fast. Saving and masking that interrupt
during replay installation restored the correct tempo.
**Director's Cut:** seven logo colour levels follow the tube's light
gradient, darker at the edges and brighter in the middle, while leaving
the scroller and geometry untouched.

### 11. Defjam Intro (1988)

A waving outlined Defjam logo over a perspective starfield with twin
synchronised scrollers. The standalone intro was reused in various game
releases during 1988–89; the associated game is not part of this restoration.
**Special restoration:** recover the executable and companion data from
the DMS disk, reconstruct the backwards decompressor and fix an inherited
Blitter direction flag that could clear the wrong memory on Kickstart 1.2.
**Director's Cut:** higher-precision fixed-point star coordinates,
double-buffered 50 Hz drawing, broad star birth positions instead of
clustering at the centre, and three brightness levels to convey depth.

### 12. Defjam/RSI Megademo v1.0 Intro (1988)

Seventy perspective stars, thirty-two orbiting blue balls multiplexed over
all eight sprites, and three fading pictures. This separately circulated
intro has no scrolltext. **Special restoration:** decode two backwards
packing stages and fix a sprite stop-coordinate overflow at raster line
256. Preserving the ninth vertical stop bit prevents DMA reading beyond
the sprite image, eliminating intermittent flickering artefacts without
changing the orbit.

### 13. Defjam/RSI Megademo No. 1, version 0.8 (1988)

My largest surviving production: six effects with animated intertitles
and a shared soundtrack. The parts include a Copper-scaled title and
sprite stars, full-width animated letters, a sword breaking a stone DEFJAM
logo, wireframe lettering, orbiting logo letters, and a closing wireframe
globe. The preserved disk identifies the historical program as v0.8;
Refined 1.0 is a modern restoration release, not the historical v1.0.

**Special restoration:** this was the most complex memory reconstruction.
An aligned Chip RAM arena preserves the old low-word pointer arithmetic,
and the recovered effects are assembled from named source files, validated
against the recovered image, and relocated with documented patches.
Signed sword coordinates and compacted bitplane buffers correct the
OCS/ECS display discrepancy. Blitter interrupt masking restores the
wireframe scroller's 50 Hz cadence.

**Director's Cut:** retain original 352-pixel lettering with Full overscan;
smooth the sword's original mouse-recorded stone-fragment paths; use more
precise fixed-point rotations and rounded orbit positions. Avoid unnecessary
Blitter work and duplicate globe edges to achieve steadier 25 Hz geometry
with the 50 Hz scroller intact. Fade the entire distant vector logo from
dark grey to white, brighten the closing brown text, shorten and make
intertitles skippable, and fade picture and soundtrack together over 2.56
seconds before returning to DOS.

## Run

In VS Code, choose **CL HDF Build**. The pre-launch
task rebuilds the entire collection, then boots the HDF. Choose
**CL HDF Existing** to skip the build and boot the existing image.

The initial supported configuration is a PAL A500, Kickstart 1.3 and
512 KiB Chip + 512 KiB slow RAM. The profile disconnects the unused floppy
drive to avoid empty-drive polling clicks, while preserving Paula audio.
The Copperline profile uses Full overscan
so Megademo Director’s Cut can display its 352-pixel Part 2 lettering.
All 20 variants have been launched individually from the collection image
using this configuration during development. The menu closes its console while a
demo is running to free memory and prevent keyboard input from leaking
back into the menu. The two large collections also started with only
512 KiB Chip after this change; the full 512 KiB-only matrix is not yet
verified.

The AmigaDOS menu accepts a number followed by Return. For example, `02`
starts Refined Test The Sprite, and `02D` starts Director's Cut. An asterisk
marks all Director's Cut choices. Use each production's usual exit controls
to return to the menu. Enter `R` for a short introduction to the restoration process;
press Return to return to the menu. `Q` exits to DOS.

## Build

The collection repository sits alongside the demo repositories:

```text
projects/
  Fenzie-Demodisk-2026/
  TYO-MightyCopperlist/
  Outrunners-TestTheSprite/
  ...
```

With Python 3, vasm, vlink, xdftool and xdms installed, run:

```sh
python3 tools/build-demodisk.py
```

Or choose **Fenzie: Build Demodisk** (the default VS Code build task).

The build:

1. Reads the explicit, chronologically ordered `demos.json` catalog.
2. Exports each local repository's `main` and, if present,
   `feature/directors-cut` to an isolated temporary build directory. It uses
   the current working tree when the chosen branch is checked out, including
   pending source edits; otherwise it reads the local Git commit. It never
   switches a sibling project’s branch or writes to its build folder.
3. Runs each demo's own resource-preparation script where needed and then
   assembles and links its own entry point with vasm/vlink. Linking uses
   `-Z` to retain initialized trailing zero bytes: Kickstart 1.x hardfile
   LoadSeg may otherwise leave stale memory in the last rows of bitplanes.
4. Copies each HUNK executable and its adjacent runtime data packs to its
   own directory. No files conflict between versions.
5. Generates the selection table and builds the small collection launcher.
6. Builds and readback-verifies a fresh 16 MiB OFS partition HDF from scratch.
   The output is replaced only after success, not by modifying an older image.

Use `--committed-only` to exclude pending working-tree edits in the sibling
demo repositories. The collection's own catalog, menu, readme and launcher
are still read from the current collection checkout. The build
never fetches or pushes repositories. `--projects PATH` overrides the
sibling-repository directory. All variant refs, commits, working-tree flags
and SHA-256 checksums of the actual outputs are recorded in the image's
`Manifest.json`.

## Edit the menu

The editable ASCII layout is `assets/menu.txt`. Its `{{DEMOS}}` placeholder
is replaced by the dates and titles from the catalog, with stars for
Director's Cut versions. The final ASCII file is `Menu.txt` at the HDF root
and in the ordinary build folder; the launcher reads it each time the menu
is displayed. Native console colours are expressed using the template's
readable tags: `[white]`, `[orange]`, `[blue]`, `[black]`, `[black-bg]`,
`[blue-bg]`, `[reset]`, and `[clear]`. The builder translates them into
AmigaDOS console control codes. The logo occupies six text rows without
a separator line. The six RGB12 colours in `assets/logo-colors.txt` are
taken from The Mighty Copperlist's palette; the build writes them to
`Logo.rgb`. A temporary graphics.library user Copper list gives each
Topaz 8 console row its own colour (using the orange pen so the white
window border is unchanged). The original palette is restored below the
logo, and the Copper list is detached and freed before running any demo
or quitting. Missing or invalid colour data falls back to native ANSI text.

The on-disk readme is separately editable in `assets/readme.txt`. It uses
the same colour tags and is displayed within the native console. Keep
the visible text within 60 columns and 24 lines, leaving room for the
return prompt in the 26-row console.

To change only the logo, decoration, instructions or readme:

```sh
python3 tools/build-demodisk.py --menu-only
```

Or choose **Fenzie: Refresh ASCII Menu** in VS Code. This refreshes only
the separate menu, readme and logo palette files in the existing collection; no demos or launcher
are recompiled. Adjust the dates, titles or order in `demos.json` and do
a full build to change the numbered selections themselves.

## Output

```text
build/
  Fenzie-Demodisk-2026.hdf    bootable OFS partition hardfile
  disk/
    Menu                   68000 AmigaDOS launcher
    Menu.txt               plain ASCII menu
    Readme.txt             short console-readable guide
    Logo.rgb               six editable RGB12 colour values (binary)
    Manifest.json          exact build provenance
    S/Startup-Sequence    starts Menu
    Demos/01/Refined/Demo
    Demos/02/Refined/Demo
    Demos/02/Directors/Demo
    ...
```

The launcher uses DOS Lock/CurrentDir, LoadSeg and UnLoadSeg to start
one of the restored demos in its own directory, then unload it when it
returns. Its console is closed before loading the demo and opened fresh
on return, so music-disk function keys do not affect the next selection. No commercial Workbench files or ROMs are included. The
Copperline configuration mounts the bare partition hardfile through
its virtual hard-drive controller; it is a bare OFS partition hardfile with 16 surfaces and 32 sectors per track,
512-byte sectors. Booting this exact collection image under other emulators
has not yet been verified.

The displayed dates are the working chronology, not claims about exact
development days. Approximate months and seasons remain approximate;
the two same-day party demos are ordered by title/number.

## Tests

```sh
python3 -B -m unittest discover -s tests -q
```

Original graphics, music, and historic material remain credited to
their respective creators. No new licence is asserted for those assets.

## Credits

The original productions are collaborations and records of the Amiga
demoscene. These are the principal known contributions across the
collection; the individual project READMEs document the specific credits
and distinguish confirmed attributions, historical mentions and unknowns.

| Scener / contributor | Contribution |
| --- | --- |
| **Mr Magoo / Fenzie (Robert Palmqvist)** | Original programming, design and text as credited for the individual productions; compilation and restoration in 2026. |
| **Lorien (Petrus Kärkkäinen)** | Graphics and fonts in several productions, including Joe Blade, Arvika Demo 2 and Megademo; Megademo ideas with Fenzie. |
| **The Black Adder (Mårten Sundling)** | Music for Vampire's Empire and the Megademo, font for Arvika Demo 2. |
| **Il Scuro** | Co-creator of Whittaker Music-Mix; programming/extraction in the embedded Sanxion production in Music Mix I. |
| **David Whittaker** | Scores in Whittaker Music-Mix as credited in the original; music in Megademo Intro. |
| **Karsten Obarski** | Music in Test The Sprite, as catalogued by Demozoo. |
| **Rob Hubbard** | Sanxion music in Music Mix I. |
| **Dr. Nobody** | Ganymed, the music in the Defjam Intro, as catalogued by Demozoo. |
| **Thomas Lopatic** | Beathoven sequencer/synthesizer identified in the Defjam Intro replay. |
| **Stéphanie of Monaco** | Sampled recording used in Arvika Demo 1 and Reaktionstest, as I recall; exact track not independently verified. |
| **Mat** | Graphics credit in the embedded Sanxion production in Music Mix I. |
| **Vyvyan, Aki the Driver and others** | Original scrolltext contributions and appearances, particularly in Arvika Demo 2. |

Thanks to my fellow members of The Young Ones, The Outrunners and Defjam,
the musicians and artists who made the original material, and the people
who preserved the disks and catalogued the releases. Special thanks to
LinuxJedi for help with Copperline's debugging and the Blitter/VBlank replay
issue, and to ChatGPT for assistance throughout the 2026 restoration.

Original code, artwork, music and historical material remain credited to
their respective creators. A restored intro is not the commercial game
with which it may once have been distributed; no new licence is asserted
over the recovered historical assets.
