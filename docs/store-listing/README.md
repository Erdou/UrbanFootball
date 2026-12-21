# Store Listing — All Languages

Garmin Connect IQ store description for Urban Football (named "Urban Football - Score & Timer" on the English store page), translated into every supported language.

## Before Pasting into the Store

- **Two parts per file:** each language file holds two texts, each introduced by a marker line that is not pasted. The text after `===== DESCRIPTION =====` goes into the store's description field; the text after `===== WHAT'S NEW =====` goes into the "What's new" field of the new version. The notes are those of version 1.1.0: for a later release, write new notes and change the version line.
- **Plain text:** the store shows the description as plain text (on the live listing, `**v1.0.2**` in What's new shows its asterisks). The language files are therefore plain text, ready to paste as they are: section titles on their own line in capitals, `- ` bullets, full URLs, no Markdown marks.
- **No title line:** the store shows the app's localized name above the description, so each file starts with its tagline.
- **Length:** the store's description field takes at most 4000 characters (Garmin developer forum reports; no official page states it). Every description here stays under 3800 characters, to leave a margin, and every What's new under 1500.
- **First lines first:** the store reportedly shows the beginning of the description (about 380 characters) before its "More" link, so the tagline and the first features are what most people read.
- **Labels:** each translation uses the on-watch labels of its language (setup questions, pause menu, Settings rows), taken from `resources-<lang>/strings.xml`.

## Images

| File | Size | Store use |
|---|---|---|
| `images/watch-1-team-colors.png` | 500 x 500 | Screenshot 1: match screen with team colors |
| `images/watch-2-large-timer.png` | 500 x 500 | Screenshot 2: match timer, large timer layout |
| `images/watch-3-clock-stopped.png` | 500 x 500 | Screenshot 3: clock stopped (START hold) |
| `images/watch-4-referee.png` | 500 x 500 | Screenshot 4: fouls and temporary exclusions |
| `images/watch-5-match-summary.png` | 500 x 500 | Screenshot 5: summary on the Save? confirmation |
| `images/watch-6-winner-stays.png` | 500 x 500 | Screenshot 6: winner stays, team letters |
| `images/cheat-sheet-controls-en.png` | 1440 x 720 | Hero image: controls cheat sheet (English) |

- **Sizes:** the [Connect IQ brand guidelines](https://developer.garmin.com/brand-guidelines/connect-iq/) give 500 x 500 px (sRGB) for store assets and 1440 x 720 px for the hero image, with one hero image per language when it holds text. They state no maximum number or file size; forum reports mention about 150 KB per image, and every file here is under 110 KB.
- **Screenshots:** simulator captures of master in English (fēnix 7 Pro, 260 x 260), placed in the fēnix 7 Pro case from the Connect IQ SDK (`Devices/fenix7pro/fenix7pro.png`, display at 91, 166, size 260). The heart rate shows `--` because no heart rate was injected in the simulator.
- **Regenerating:** `tools/make_watch_shots.py --screen=91,166,260 fenix7pro.png images NAME=capture.png …` for the screenshots; `tools/make_cheat_sheet.py images/cheat-sheet-controls-en.png` for the cheat sheet (needs Pillow and the Inter fonts; set `INTER_DIR` if they are not in `/usr/share/fonts/opentype/inter`). Redraw the cheat sheet whenever the controls change.

## Languages

| Language | File |
|---|---|
| English | [en.md](en.md) |
| Arabic | [ara.md](ara.md) |
| Bulgarian | [bul.md](bul.md) |
| Chinese (Simplified) | [zhs.md](zhs.md) |
| Chinese (Traditional) | [zht.md](zht.md) |
| Croatian | [hrv.md](hrv.md) |
| Czech | [ces.md](ces.md) |
| Danish | [dan.md](dan.md) |
| Dutch | [dut.md](dut.md) |
| Estonian | [est.md](est.md) |
| Finnish | [fin.md](fin.md) |
| French | [fre.md](fre.md) |
| German | [deu.md](deu.md) |
| Greek | [gre.md](gre.md) |
| Hebrew | [heb.md](heb.md) |
| Hungarian | [hun.md](hun.md) |
| Indonesian | [ind.md](ind.md) |
| Italian | [ita.md](ita.md) |
| Japanese | [jpn.md](jpn.md) |
| Korean | [kor.md](kor.md) |
| Latvian | [lav.md](lav.md) |
| Lithuanian | [lit.md](lit.md) |
| Malay | [zsm.md](zsm.md) |
| Norwegian (Bokmål) | [nob.md](nob.md) |
| Polish | [pol.md](pol.md) |
| Portuguese | [por.md](por.md) |
| Romanian | [ron.md](ron.md) |
| Russian | [rus.md](rus.md) |
| Slovak | [slo.md](slo.md) |
| Slovenian | [slv.md](slv.md) |
| Spanish | [spa.md](spa.md) |
| Swedish | [swe.md](swe.md) |
| Thai | [tha.md](tha.md) |
| Turkish | [tur.md](tur.md) |
| Ukrainian | [ukr.md](ukr.md) |
| Vietnamese | [vie.md](vie.md) |
