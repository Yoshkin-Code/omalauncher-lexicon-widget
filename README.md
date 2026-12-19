# lexicon

A 2×2 home-screen widget for [Omalauncher](https://github.com/SimonSchubert/omalauncher) and a tile for
the portable [lexicon skill](https://github.com/Yoshkin-Code/lexicon). Add a word on the home screen by
typing or dictating it; the assistant meets it again when it writes to you. Both sides use one plain JSON
list, with no lock-in to an AI vendor or an operating system.

The widget is OWL, in the launcher. The skill lives in
[its own repository](https://github.com/Yoshkin-Code/lexicon): Markdown that works on Linux, macOS and
Windows, needing only the JSON file.

## Screenshots

| the tile | the full view |
|---|---|
| ![The 2×2 tile on home, with a word and the new-word field](preview.png) | ![My words with search, sorting and mention counts](screenshots/view.png) |

Both screenshots use the English interface and sample words. `preview.png` is also the store preview.

## Features

- **The tile**, 2×2 (and no smaller), shows the number of words, the newest word and how often it's been used.
  The count is highlighted while there are words older than 30 days.
- **Add a word** in the tile's field, or tap the microphone and dictate it. A word that's already in the list
  isn't added twice.
- **Automatic explanations, off by default.** Turn on **Explain new words** in Settings and every new word is
  sent to the launcher's default AI agent for a short explanation in the phone's language. For example,
  on an English phone, *lucid* might get “Clear and easy to understand.” The answer appears on the word's
  detail page and is cached in `notes.json`. Without an installed agent the switch stays off.
  OpenCode, Claude Code, Codex and Gemini CLI are supported; the agent's own model is used.
- **My words** (tap the tile) lists words newest first with their dates and usage counts. Search as you type
  and sort by date, alphabet or usage. Words older than 30 days are marked.
- **Frequency**, in Settings: 2% by default, meaning about one reply in fifty uses a
  saved word. It is written to `config.json`, the same file the skill reads, so a change applies at once.
- **Where to use words**, in Settings: chat, voice, or both (both by default). Written to
  `config.json` too, so the skill reads it and can keep a word to written replies, to spoken ones, or to
  either.
- **Word details:** tap a row to read or request an explanation, rename a word, or delete it with confirmation.
- **Language**: the interface switches to Russian on Russian-language phones and defaults to English
  everywhere else. Dates and AI explanations follow the phone's language independently.
- **Any agent**: the [skill](https://github.com/Yoshkin-Code/lexicon) is plain Markdown and reads a plain
  JSON file, so it fits OpenCode, Claude Code, Codex, Gemini CLI or any other agent that can load a skill or
  custom instructions.
- **One list**: the agent and the home screen read and write the same file, so a word saved in either place
  shows up in the other.
- **Private by default**: the list is a local JSON file. Requesting an explanation sends that word to your
  AI agent and its provider. Automatic requests for new words are opt-in.
- **On only when the AI is set up for it**: if no global rule mentions the lexicon, the widget asks and stays
  inactive until one does (see [First start](#first-start)).

## How the two sides meet

One file, in the user's home folder:

| system | file |
|---|---|
| Linux, macOS | `~/.lexicon/words.json` |
| Windows | `%USERPROFILE%\.lexicon\words.json` |

It is a JSON array that the widget and the skill both understand:

```json
[
  { "word": "serendipity", "added": "2026-12-06", "used": 2 },
  { "word": "wanderlust", "added": "2026-12-05", "used": 0 }
]
```

`added` is `YYYY-MM-DD`; `used` may be missing and reads as 0. Edit it by hand if you like — the widget reads
the file again the moment it changes, and the skill reads it fresh before every answer.

The widget keeps explanations apart, in `~/.lexicon/notes.json` (on Windows,
`%USERPROFILE%\.lexicon\notes.json`), so `words.json` stays the simple list the skill expects:

```json
{
  "lucid": {
    "text": "Clear and easy to understand.",
    "lang": "en"
  }
}
```

`lang` is the language the explanation was written in. If the phone's language changes, open the word
and tap **Ask the assistant** for a fresh explanation. Removing or renaming a word drops its note.

The rate is a second small file beside them, `~/.lexicon/config.json`:

```json
{ "rate": 2 }
```

It says what share of the assistant's own replies should carry a saved word. The widget's stepper and the
skill's `/lexicon rate` command write the same number, and the skill reads it fresh; the widget shows a
change the moment you tap. It stays out of `words.json`, which remains the plain list both sides expect.

## Requirements

- **Omalauncher** for Android, with OWL 16 or newer (every current release). The dictation button uses
  Android's speech recognizer, so it works on the phone. On an Omarchy desktop with the
  [Omalauncher plugin](https://github.com/SimonSchubert/omalauncher-omarchy-plugin) the tile and typing work,
  but there's no dictation.
- **`jq`** in the Arch userland (`pacman -S jq`); the widget's `requires` asks for it. The skill needs no
  shell tools at all.
- **An AI agent** that can load a skill (`SKILL.md`) or custom instructions. The widget works without one, but
  then nothing reads the list back and explanations stay off.
- **An agent that can answer without a terminal** for explanations: OpenCode (`opencode run`), Claude Code
  (`claude -p`), Codex (`codex exec`) or Gemini CLI (`gemini -p`). The widget asks the launcher's default agent;
  another default agent shows a failed explanation with a retry button. For OpenCode it uses the model chosen
  in OpenCode's own config, the same one the model widget sets.
- **A lexicon rule in the AI's global instructions**. The widget checks the usual files and stays inactive
  until it finds the rule; the setup screen shows the rule so you can copy it in.

## The skill

The skill is not copied into this repository. It lives in
[Yoshkin-Code/lexicon](https://github.com/Yoshkin-Code/lexicon) and is installed from there:

```sh
git clone https://github.com/Yoshkin-Code/lexicon.git
```

Copy its `SKILL.md` (or the whole folder) into your agent's skills folder — for example
`~/.config/opencode/skill/lexicon/` for OpenCode or `~/.claude/skills/lexicon/` for Claude Code. The
[skill's README](https://github.com/Yoshkin-Code/lexicon#install) has the other agents and the custom
instructions route.

## Install

```sh
git clone https://github.com/Yoshkin-Code/omalauncher-lexicon-widget.git
cd omalauncher-lexicon-widget

mkdir -p ~/.config/omalauncher/widgets
cp widget.owl ~/.config/omalauncher/widgets/lexicon.owl
```

The tile appears on home within a second; drag it where you like. Then install the
[skill](#the-skill) and add the rule below to the AI's **global instructions** (see
[the snippet](#the-rule)). The widget's setup screen shows the rule and copies it to the clipboard, or opens
the file for you to paste it into.

On the phone you can also check the widget the way the launcher sees it:

```sh
owl-check ~/.config/omalauncher/widgets/lexicon.owl
```

It prints the layout errors and a path to a PNG of the tile and of the full view.

## First start

The widget only turns on once a global AI rule mentions the lexicon. It looks for the word `lexicon` in the
usual global instruction files of agents in Linux:

- `~/.config/opencode/AGENTS.md` (OpenCode)
- `~/.claude/CLAUDE.md` (Claude Code)
- `~/.codex/AGENTS.md` (Codex)
- `~/.gemini/GEMINI.md` (Gemini CLI)
- `~/AGENTS.md` (the AGENTS.md convention)

If none of them mentions it, the tile says **setup needed** and the widget stays inactive: no word field, no
microphone, no list. Tap the tile to open the setup:

- **copy the rule** copies the snippet to the clipboard, so you can paste it into one of those files yourself;
- **open the rules** opens that file in the editor (`omarchy-edit`) if you'd rather write your own;
- **not now** closes it and leaves the widget off.

The files are watched, so the widget turns on as soon as the rule is there — and off again if you remove it.
The rule lives in the AI's instructions, not in the widget, so it works for whichever of those agents you
use.

Explanations have a second condition: an AI agent must be installed and chosen as the launcher's default. If
it isn't, the switch in the full view stays empty and the hint says so. Install one in the launcher's agent
settings (the prompt bar's agent menu), then the switch becomes available.

### The rule

```markdown
## Lexicon

Use the lexicon skill (https://github.com/Yoshkin-Code/lexicon) for the words in ~/.lexicon/words.json:
weave them into text you write to the user where they fit naturally, use each exactly as saved, and
rotate among them.

Strict, every reply: before you send, check the text for saved words, and for each one that appears —
used, quoted or in a grammatical form — raise its used count by 1 in the file and save it. A reply that
names a saved word without bumping its count is a bug.
```

On Windows, write `%USERPROFILE%\.lexicon\words.json` instead of the `~` path.

## Use

- **Tile**: type a word and press Enter; the microphone changes colour while it listens,
  and another tap stops the dictation and adds what it heard.
- **One shape per word**: what you type or dictate is stored lower case, with one space between words and
  no punctuation around them, so a dictated *Sustainable.* becomes `sustainable`. Hyphens and apostrophes
  inside the word stay, and an entry with no letter or digit left is dropped.
- **Find or add**: tap the tile and start typing. Enter opens an exact match or the first result; with no
  matches it saves the new word. Tap **+ Add** to save a shorter word even if it matches part of another.
  Tap **Newest first** to change the order.
- **Word details**: tap a row to see its meaning. **Ask the assistant** requests an explanation even when
  automatic explanations are off. With them on, adding a new word in the full view opens its details;
  adding from home leaves the explanation there for later. **Try again** retries a failed request.
- **Edit or delete**: tap **Rename** and save with Enter or **Save**. **Delete** asks first, as does
  **Remove older words** in Settings, which applies to all words more than 30 days old.
- **Settings**: use the slider to change frequency from 1 to 100%, or tap − or + for one-percent steps.
  Choose chat, voice or both, and turn automatic explanations on or off. Changes apply immediately.
- **Dictation speaks the phone's language**, not the widget's: Android recognizes it with the phone's speech
  recognizer. A word in another language is best typed by hand.
- **Usage counts** (`×3`) come from whatever uses the list. The skill bumps a word's count when it uses the
  word in something it writes; adding, explaining, editing or removing doesn't change the count.

The skill's commands, from the agent:

- add a word;
- write a short text with a few saved words;
- list the words;
- remove one or several;
- offer to drop the words older than a month.

See the [skill repository](https://github.com/Yoshkin-Code/lexicon) for the exact rules.

## How it works

- `source words = file("~/.lexicon/words.json") json` — re-read whenever the file changes, no polling. A
  missing file reads as empty, so the first word creates it.
- The widget embeds a small `sh` helper: `jq` updates the JSON, and words are passed through `sh()` so a word
  with spaces or quotes stays one argument. No separate script, no path from one machine.
- `source said = android.speech` adds the transcript when dictation stops. `strings { en { … } ru { … } }`
  keeps the text in the phone's language.
- `source ag = android.agents` gives the launcher's default agent. **explain new words** is off by default;
  when on, the helper writes `status.json`, starts `explain-run.sh` detached with `setsid` (so a slow model
  isn't cut off by `run`'s 30-second limit), and the runner calls the agent without a terminal. The answer goes
  to `notes.json`; the word's detail page reads it from there and shows *asking…* until it arrives.
- The runner keeps the word and explanation apart: `notes.json` maps a word to `{text, lang}`. The skill never
  reads it, and `words.json` keeps only `word`, `added` and `used`.
- `source config = file("~/.lexicon/config.json") json` reads the rate; the helper's `rate` case writes it with
  `jq` and the stepper shows the new value before the file watcher reports it. A missing file reads as empty,
  and the widget shows the default 2%.
- Editing calls the helper's `rename`: one word is replaced in place, a duplicate target changes nothing, and
  the old note is dropped so the next explanation matches the new spelling.
- The widget is active when any of the global instruction files above contains `lexicon`. **copy the rule**
  puts the snippet on the clipboard and the file watcher turns the widget on as soon as you paste it in, with
  no restart. The widget never writes into those files itself.
- One self-contained `.owl` file: copy it, and the launcher does the rest. The skill lives in its own
  [repository](https://github.com/Yoshkin-Code/lexicon): one Markdown file and one JSON path; nothing to build.

## Updating

Keep `en` as the default in `strings` and publish screenshots with English labels, dates and sample words.
Change `widget.owl`, bump `meta.version`, copy it to the widgets folder and run `owl-check`. Words stay
in `words.json` and explanations in `notes.json`, outside the widget file.

## License

MIT — see [LICENSE](LICENSE).
