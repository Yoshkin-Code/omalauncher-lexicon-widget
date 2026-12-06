---
name: lexicon
description: >
  Personal vocabulary coach. Add words with "/lexicon <word>" — it saves the word and, when the
  word is not in your usual language, shows its translation (shown once, never stored). Run
  "/lexicon" without arguments to write a short text that weaves your saved words in naturally.
  Use "/lexicon list" to view, "/lexicon remove <word>" to drop words you have learned, and
  "/lexicon prune" to offer to drop words older than a month.
---

# Lexicon

A personal vocabulary that grows as you meet new words, and a writer that makes you meet them again.

This skill works on any OS and with any agent that can read a skill or custom instructions: it only
needs one plain JSON file, no shell tools.

## Storage

Words live in one JSON file in the user's home folder:

- Linux and macOS: `~/.lexicon/words.json`
- Windows: `%USERPROFILE%\.lexicon\words.json`

Resolve the home folder the way your platform does. The file is the same one the lexicon widget for
Omalauncher reads and writes, so both sides stay in sync. Create the folder (`.lexicon`) and the file
if they are missing, and keep it valid JSON. Each entry is an object:

```json
{ "word": "example", "added": "2026-12-06", "used": 2 }
```

The `added` date records when each word was saved. It's used to spot words the user has long since
learned, so they can be offered for removal and the list stays short enough to scan quickly. `used`
counts how many times you have woven the word into a reply; leave it at 0 (or out) for new words, and
bump it each time the word actually shows up in what you write.

The file is the single source of truth for what the user is learning. Read it fresh before acting, and
write it back after every change. When the list is long, keep only the words you actually use in your
reply — never paste the whole list into an answer.

The home-screen widget may keep short explanations beside the list in `notes.json`, the same folder. That
file is a cache for the widget, not part of the list: don't read it when writing with the words, and don't
write to it.

## Commands

### `/lexicon <word>` — add a word

1. Trim the word but keep the exact form the user gave.
2. If it is already in the file, say so and stop.
3. Append it with today's date and a `used` count of 0, and save.
4. Language check: if the word is not in the language the user normally writes to you, reply with its
   translation into the user's language (add a transliteration too when the script differs). Show the
   translation exactly once and stop — do not store it and never reuse it later. The word itself stays
   in the file exactly as typed, and is used only in texts written in its own language.

### `/lexicon` — write with my words

1. Read the current list.
2. If it is empty, say there are no saved words and explain `/lexicon <word>`.
3. Otherwise write a short text (a few sentences to a short paragraph) in the user's language, on a
   topic of your choosing, that uses two or three of the saved words that are in that same language and
   fit the topic naturally. Pick only words that genuinely belong there — never force one in. Use each
   word exactly as it was saved — never translate or transliterate it into the text. Skip words in other
   languages; they belong in texts written in those languages. The words should sit so naturally a reader
   barely notices them — roughly one or two percent of the words. Never list, bold, or explain the target
   words unless the user asks.
4. After writing, bump `used` by 1 for each word you actually used, and save.

### `/lexicon list`

Print the words as a plain list, newest first, with a count.

### `/lexicon remove <word>`

Remove the word and confirm. Accept several words at once, space-separated.

### `/lexicon prune` — offer to drop old words

1. Read the current list.
2. Find words whose `added` date is more than 30 days ago.
3. If there are none, say the list is fresh.
4. Otherwise list those words with their dates and ask which to remove, or offer to remove all of them.
   Remove only the words the user confirms, then save.

## Rules

- Only words the user adds go into the file. Never add words on your own.
- Keep the file where it is: other tools and the home-screen widget read the same path.
- Never write tokens, personal notes or translations into the file; it holds words, dates and counts only.
