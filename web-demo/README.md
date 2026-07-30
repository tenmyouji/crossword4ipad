# Crossword · Pencil Demo (web)

A self-contained web port of the `crosswordapp` iPad prototype, meant to be hosted at
**crossword-demo.amandaleiva.ca** as a playable demo of the app.

Everything lives in a single file: [`index.html`](index.html). No build step, no
dependencies, no server code. The puzzle word/clue bank and seed puzzles are embedded
inline (generated from `crosswordapp/crossword_entries.json` and
`crosswordapp/crossword_seed_puzzles.json`).

## Hosting

Upload `index.html` as the site's root document on any static host
(S3 + CloudFront, Cloudflare Pages, Netlify, GitHub Pages, nginx, …). That's it.

Local preview:

```bash
npx serve web-demo
```

## What it does (parity with the iPad app)

- **Puzzle engine** — the same model and generator ported to JavaScript: template
  fill-solver with a word index, the seed-puzzle fallback, clue numbering, active-word
  highlighting, check (incomplete / incorrect / correct), restart, show answers, the
  completion banner, and the timer. Generation runs client-side in a few milliseconds.
- **Sizes** — 5×5, 10×10, 15×15, and 20×20. The 20×20 is composed from four diagonal
  5×5 blocks (the same staircase layout the app's stacked seed puzzles use).
- **Difficulties** — Easy / Medium / Hard, using the same score ranges as the app.
- **Input** — write letters directly into a cell with an Apple Pencil / stylus / finger /
  mouse, **or** type them (physical keyboard, plus an on-screen keypad for touch devices).
  A tap selects a square and toggles direction; writing selects the square you're writing in.

## Handwriting recognition

Recognition works the **same way as the iPad version**: each cell captures the pen
strokes as timed *digital ink* and sends them to Google's Digital Ink handwriting
recognition — the same model family ML Kit Digital Ink uses on the app. Behavior mirrors
the app:

- A short quiet delay (~1.4 s) after the last stroke before the ink is recognized, so
  multi-stroke letters (H, T, X, …) finish first.
- The best single A–Z candidate is committed, then selection auto-advances.
- If nothing recognizes, the ink stays put and any existing letter is left unchanged.
- A scribble / cross-out over a filled cell deletes that letter.

**This one feature needs network access** (a POST to
`inputtools.google.com`). If the device is offline or that endpoint is blocked, drawing
still shows ink but won't commit — typing / the on-screen keypad always works as the
reliable fallback. Everything else in the demo runs fully offline.

## Notes

- `index.html` is the single source of truth — the puzzle data is already embedded, so
  there is nothing to regenerate for normal edits.
- iPad-focused: the board uses pointer events and disables page zoom while writing.
