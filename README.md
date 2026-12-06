# lexicon

A 2×2 home-screen widget for [Omalauncher](https://github.com/SimonSchubert/omalauncher), the Android launcher
that runs Arch Linux and draws widgets in [OWL](https://github.com/SimonSchubert/omarchy-widgets/blob/main/docs/LANGUAGE.md).

It keeps a personal vocabulary: add a word by typing or dictating right on the tile, see the newest one at a
glance, and open the widget for the full list, usage counts and a 30-day cleanup.

The words live in the same JSON file as the `lexicon` skill for [OpenCode](https://opencode.ai), so a word
saved by your agent and a word dictated on the home screen end up in one list.

<img src="preview.png" alt="the tile" width="180"> <img src="screen.png" alt="the full list" width="300">

The screenshots show the Russian interface; the widget follows the phone's language and falls back to English.

## Features

- **The tile**, 2×2 (and no smaller), shows the number of words, the newest word and how often it's been used.
  The count turns accent-coloured while there are words older than 30 days.
- **Add a word** in the tile's field, or tap the microphone and dictate it. A word that's already in the list
  isn't added twice.
- **The full view** (tap the tile) lists every word newest first with its date and usage count, marks words
  older than 30 days, and removes one with ✕ or all old ones with one button.
- **In your language**: English and Russian for now; the widget follows the phone's language (OWL 16).
- **Private**: the list is a plain local JSON file; nothing is sent anywhere.
- **Synced with the `lexicon` skill**: the agent's `/lexicon <word>` and the widget write the same file.
- **On only when the AI is set up for it**: if the global rules don't mention the lexicon, the widget asks
  and stays inactive until they do (see [First start](#first-start)).

## Requirements

- **Omalauncher** for Android, with OWL 16 or newer (every current release). The dictation button uses
  Android's speech recognizer, so it works on the phone. On an Omarchy desktop with the
  [Omalauncher plugin](https://github.com/SimonSchubert/omalauncher-omarchy-plugin) the tile and typing work,
  but there's no dictation.
- **`jq`** in the Arch userland (`pacman -S jq`); the widget's `requires` asks for it, and `lexicon.sh`
  uses it.
- **`lexicon.sh`**, the small helper the widget runs to add, remove and prune words. Copy it from this repo;
  the `lexicon` skill for OpenCode keeps its words in the same file but doesn't ship this script.
- **A lexicon rule in the AI's global rules** (`~/.config/opencode/AGENTS.md`). The widget checks for it and
  stays inactive until it's there; the setup screen offers to add it. This is what makes the assistant
  actually use the words, not just store them.

## Install

```sh
git clone https://github.com/Yoshkin-Code/omalauncher-lexicon-widget.git
cd omalauncher-lexicon-widget

mkdir -p ~/.config/omalauncher/widgets ~/.config/opencode/lexicon
cp widget.owl ~/.config/omalauncher/widgets/lexicon.owl
cp lexicon.sh ~/.config/opencode/lexicon/lexicon.sh
chmod +x ~/.config/opencode/lexicon/lexicon.sh
```

The tile appears on home within a second; drag it where you like. If you already use the `lexicon` skill,
point it at the same list and keep one copy of the script — the widget and the skill stay in sync because
both read and write `~/.config/opencode/lexicon/words.json`.

On the phone you can also check the file the way the launcher sees it:

```sh
owl-check ~/.config/omalauncher/widgets/lexicon.owl
```

It prints the layout errors and a path to a PNG of the tile and of the full view.

## First start

The widget only turns on once the AI's global rules tell it to use the lexicon. It reads
`~/.config/opencode/AGENTS.md`; if `lexicon` isn't mentioned there, the tile says **setup needed** and the
widget stays inactive: no word field, no microphone, no list.

Tap the tile to open the setup:

- **add the rule** appends a short `## Lexicon` section to that file for you;
- **open the rules** opens the file in the editor (`omarchy-edit`) if you'd rather write your own;
- **not now** closes it and leaves the widget off.

The file is watched, so the widget turns on as soon as the rule is there — and off again if you remove it.

<img src="setup.png" alt="setup needed" width="180"> <img src="setup-screen.png" alt="the setup screen" width="300">

## Use

- **Tile**: the field says "new word" (or "слово" on a Russian phone). Type and press Enter; the microphone
  starts and stops dictation and adds what it heard.
- **Full view**: tap the tile. The list is newest first. Tap ✕ on a row to remove that word, or
  **remove all old** to drop everything older than 30 days. Dates are the day each word was added.
- **Dictation speaks the phone's language**, not the widget's: Android recognizes it with the phone's
  speech recognizer. A word in another language is best typed by hand.
- **Usage counts** (`×3`) come from whatever uses the list. The `lexicon` skill bumps a word's count when it
  uses the word in something it writes; adding or removing on the tile doesn't change the count.

The list is `~/.config/opencode/lexicon/words.json`:

```json
[
  { "word": "serendipity", "added": "2026-12-06", "used": 2 },
  { "word": "эйфория", "added": "2026-12-05", "used": 0 }
]
```

`added` is `YYYY-MM-DD`, `used` may be missing (read as 0). Edit it by hand if you like; the widget reads the
file again the moment it changes. The helper does the same work from a shell:

```sh
lexicon.sh add "serendipity"        # append with today's date, unless it's already there
lexicon.sh remove "serendipity"     # drop it
lexicon.sh use "serendipity"        # bump the usage count
lexicon.sh remove-old 2026-11-06    # drop everything added before that date
```

## How it works

- `source words = file("~/.config/opencode/lexicon/words.json") json` — re-read whenever the file changes,
  no polling. A missing file reads as empty, so the first word creates it.
- Adding and removing run `lexicon.sh` through `run("bash … ${sh(word)}")`, so a word with spaces or quotes
  stays one argument. Only `jq` and coreutils are needed.
- `source said = android.speech` adds the transcript when dictation stops. `strings { en { … } ru { … } }`
  keeps the text in the phone's language.
- `source rules = file("~/.config/opencode/AGENTS.md")` and `contains(lower(rules), "lexicon")` decide whether
  the widget is active. **add the rule** runs `grep -qi lexicon … || printf … >> …`, so it's a no-op once the
  rule is there; the same file watcher turns the widget on without a restart.
- One self-contained `.owl` file: copy it, and the launcher does the rest. The helper script is a separate
  file because the same script is shared with the skill.

## Updating

Change `widget.owl`, bump `meta.version`, run `owl-check`, and copy it to the widgets folder again. Words stay
in `words.json`, outside the widget file.

## License

MIT — see [LICENSE](LICENSE).
