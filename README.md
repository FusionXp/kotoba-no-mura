# Kotoba no Mura (言葉の村)

![Kotoba no Mura](docs/share.png)

> **Work in progress · v0.1.** The full story can be played, but art, voices and balance are still changing.

A cozy pixel-art life game for learning Japanese from zero, made with Godot 4.

You bought an old house in Kotobamura, a rural village in Japan, but you don't speak Japanese. Learn the language, make friends and bring the village back to life. The game is in Spanish, for Spanish speakers learning Japanese.

**Website:** https://fusionxp.github.io/kotoba-no-mura/

**Play now:** [in your browser](https://fusionxp.github.io/kotoba-no-mura/jugar/) · [download for Windows](https://fusionxp.github.io/kotoba-no-mura/descargas/KotobaNoMura-v0.1-Windows.zip) (46 MB)

## Features

- **Story:** 12 chapters, from the train station to New Year, with 46 lessons (JLPT N5 and N4)
- **Writing:** all hiragana and katakana, and your first kanji
- **Everyday Japanese:** greetings, introductions, numbers, shopping, weather, trains, giving reasons and advice
- **Help that fades:** romaji and Spanish disappear little by little (press T to see the translation)
- **Spaced review:** missed words come back after 1, 2, 4, 7 and 14 days
- **Village life:** day and night clock, 4 seasons, rain and snow, and 4 festivals (はなみ, たなばた, つきみ, ゆきみ)
- **Your house:** rebuilt in stages and filled with furniture labeled in Japanese
- **Neighbors:** daily schedules, homes, friendship diary, gifts, and romance with Rei, Minori and Shiori
- **Places:** village, Ishida farm, temple hill, snowy mountain, school, apartments and a trip to Tokyo
- **Minigames:** falling kana, fishing, konbini cashier, cooking, library stories and office work
- **Portraits** with 6 expressions that talk and blink, and **human voices** made with VOICEVOX

## Controls

| Action | Keyboard | Mobile |
| --- | --- | --- |
| Move | Arrows or WASD | On-screen arrows |
| Talk / use | Enter, Space or E | A button |
| Menu | Esc | "Menú" button |
| Bag | I or Tab | "Bolsa" button |
| Show translation | T | Tap the text |

## How to run

### Windows

1. Download [KotobaNoMura-v0.1-Windows.zip](https://fusionxp.github.io/kotoba-no-mura/descargas/KotobaNoMura-v0.1-Windows.zip) and unzip it.
2. Open `KotobaNoMura.exe`. If Windows SmartScreen appears, click **More info → Run anyway** (the game is not code-signed yet).

### From source

1. Install [Godot 4.7](https://godotengine.org/) (standard version).
2. Open Godot, choose **Import** and select `project.godot`.
3. Press **F5** to play.

## Builds

- **Web:** the `Web` export preset writes the game to `docs/jugar/`, so GitHub Pages serves it at `/jugar/`. In Godot, go to **Project → Export…**, choose **Web** and click **Export Project** (without debug).
- **Windows:** export the `Windows` preset to `build/KotobaNoMura.exe` (ignored by git), zip it with `LEEME.txt` and put the zip in `docs/descargas/`.

## Project structure

| Folder | Content |
| --- | --- |
| `scripts/` | Game logic (GDScript) |
| `datos/` | Lessons, dialogs, routines and romance data |
| `escenas/` | Godot scenes: maps, interiors and UI |
| `assets/` | Sprites, audio, fonts and icon |
| `herramientas/` | Python scripts that draw sprites and make sounds, and the voice generator |
| `docs/` | Project website (GitHub Pages) |

## Tools

Sprites and sounds are generated with Python (Pillow and numpy) from `herramientas/python/`, for example `retratos.py` (portraits), `muebles.py` (furniture), `tokio.py` and `granja.py` (maps) and `audio.py` (music and effects).

### Voices

1. Open VOICEVOX and wait until it loads.
2. In Godot open `herramientas/generar_voces.tscn` and press **F6**.
3. When it says "¡Listo!", close the window and go back to the editor so it imports the audio.

If a line has no audio, the game uses the system voice and writes it to `user://voces_faltantes.txt`.

## Roadmap

- [x] Full story, lessons and village life
- [x] Farm, Tokyo, snowy mountain and new school rooms
- [ ] Redesign of the village buildings
- [ ] Voices for every line
- [x] Web build on GitHub Pages
- [x] Windows download
- [ ] Android, macOS and Linux builds

Found a bug? [Open an issue](https://github.com/FusionXp/kotoba-no-mura/issues).

## License

- **Code** (`scripts/`, `datos/`, `herramientas/`): MIT, see [LICENSE](LICENSE).
- **Art, music and story** (`assets/`, `escenas/`): © Joel Serrano, all rights reserved.
- **Font:** DotGothic16, SIL Open Font License (`assets/fuentes/OFL.txt`).
- **Voices:** VOICEVOX (四国めたん, 白上虎太郎, 猫使ビィ, もち子さん, 青山龍星, 玄野武宏, 春日部つむぎ, 麒ヶ島宗麟, 冥鳴ひまり, 雨晴はう, WhiteCUL, ちび式じい, 九州そら, 剣崎雌雄, 雀松朱司), used under each character's terms.
- Made with [Godot Engine](https://godotengine.org/) (MIT).

Created by Joel Serrano ([@FusionXp](https://github.com/FusionXp)).
