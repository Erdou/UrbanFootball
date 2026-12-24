# Store Listing — All Languages

Garmin Connect IQ store description for Urban Football (named "Urban Football - Score & Timer" on the English store page), translated into every supported language.

## Before Pasting into the Store

- **Two parts per file:** each language file holds two texts, each introduced by a marker line that is not pasted. The text after `===== DESCRIPTION =====` goes into the store's description field; the text after `===== WHAT'S NEW =====` goes into the "What's new" field of the new version. The notes are those of version 1.2.0, followed by those of 1.1.2, 1.1.1 and 1.1.0, published in the days before it: the store shows only the notes of the latest version, and most watches update straight from 1.0.2. For a later release, write new notes above and drop the versions most people already have.
- **Plain text:** the store shows the description as plain text (on the live listing, `**v1.0.2**` in What's new shows its asterisks). The language files are therefore plain text, ready to paste as they are: section titles on their own line in capitals, `- ` bullets, full URLs, no Markdown marks.
- **No title line:** the store shows the app's localized name above the description, so each file starts with its tagline.
- **Store languages:** the store offers 28 languages for a listing (checked on 2026-12-22). It has no Arabic, Bulgarian, Estonian, Latvian, Lithuanian, Romanian, Turkish, Ukrainian or Vietnamese: those nine files and hero images are kept, but not online. It has two Portuguese listings: [por.md](por.md) goes into Português (Brasil), which matches the watch labels, and [por-pt.md](por-pt.md) into Português (Portugal).
- **Large updates:** changing every language and image in one submission ended in a generic server error for 1.1.0; submitting the changes in several steps worked.
- **Length:** the store's edit page takes at most 50 characters for the title, 4000 for the description and 4000 for What's new. Every description here stays under 3800 characters, to leave a margin, and every What's new under 2700.
- **First lines first:** the store reportedly shows the beginning of the description (about 380 characters) before its "More" link, so the tagline and the first features are what most people read.
- **Labels:** each translation uses the on-watch labels of its language (setup questions, pause menu, Settings rows), taken from `resources-<lang>/strings.xml`.

## Images

| File | Size | Store use |
|---|---|---|
| `images/hero/hero-1440x720-<lang>.jpg` | 1440 x 720 | Hero image, one per language (same codes as the language files, `en` for English) |
| `images/hero/hero-1440x720-no-text.jpg` | 1440 x 720 | Hero image without headline, the base of the translated ones |
| `images/preview-1-large-timer.jpg` | 500 x 500 | Preview 1: match timer, large timer layout; also the cover image |
| `images/preview-2-team-colors.jpg` | 500 x 500 | Preview 2: match screen with team colors |
| `images/preview-3-referee.jpg` | 500 x 500 | Preview 3: referee tools, fouls and temporary exclusions |
| `images/preview-4-clock-stopped.jpg` | 500 x 500 | Preview 4: clock stopped (START hold, or a hold of the bottom half of the screen on watches without UP / DOWN buttons) |
| `images/preview-5-warm-up.jpg` | 500 x 500 | Preview 5: warm-up before kick-off |
| `images/cheat-sheet-controls-en.png` | 1440 x 720 | Controls cheat sheet (English), not online: the five screen images are taken by the previews |

- **Sizes:** the [Connect IQ brand guidelines](https://developer.garmin.com/brand-guidelines/connect-iq/) give 500 x 500 px (sRGB) for store assets and 1440 x 720 px for the hero image, with one hero image per language when it holds text. The store's edit page takes at most 5 screen images under 150 KB each, a hero image up to 2048 KB per language and a cover image under 300 KB (JPG, GIF or PNG). Every file here is under 150 KB.
- **Photos:** the hero and preview pictures were made with an AI image generator from the simulator captures of version 1.1.0 (the watch shown is generic and carries no brand). The screens match the app; the heart rate shows `--` as in the captures.
- **Headlines:** the English hero keeps the generator's headline ("Score, timers & referee tools for 5-a-side"). The other languages are drawn by `tools/make_hero_images.py` on the image without text, with the football terms of each language file; where the full sentence did not fit, the second line is shortened (for example "& arbitrage" in French). The translations have not been reviewed by native speakers.
- **Regenerating:** `tools/make_hero_images.py images/hero/hero-1440x720-no-text.jpg FONT_DIR images/hero` for the translated heroes (needs Pillow with Raqm, fontTools and the Google Fonts listed at the top of the script); `tools/make_cheat_sheet.py images/cheat-sheet-controls-en.png` for the cheat sheet (needs Pillow and the Inter fonts; set `INTER_DIR` if they are not in `/usr/share/fonts/opentype/inter`). Redraw the cheat sheet whenever the controls change.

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
| Portuguese (Brazil) | [por.md](por.md) |
| Portuguese (Portugal) | [por-pt.md](por-pt.md) |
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
