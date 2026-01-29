# snapshoot.nvim

A minimal Neovim plugin that creates **literal screenshot-style PNGs** of selected code.

No syntax highlighting.  
No themes.  
No visual tricks.

Just exactly what you see in the editor, captured as an image.

---

## What this plugin does

`snapshoot.nvim` takes a **visual selection** and generates a PNG image containing:

- The **relative file path** (from the project root)
- **Line numbers**
- The **exact selected code**, rendered as-is
- A **timestamped filename**

The result should feel like a raw screenshot — not a styled render.

---

## Step 1: Capture the selection

### User flow

1. User selects one or more lines in **Visual mode**
2. User presses a keymap  
   Example: `<leader>ss`
3. The plugin captures:
   - Selected lines
   - Starting line number
   - Relative file path (from current working directory)

### Rules

- Visual selection only
- Whitespace is preserved exactly
- No formatting, trimming, or transformations
- No full-buffer capture (for now)

---

## Step 2: Generate the image

### Image layout (top → bottom)

#### 1. Header
- Relative file path (e.g. `src/utils/math.lua`)
- Single line
- Left-aligned

#### 2. Body
- Line numbers on the left
- Code lines on the right
- Monospaced font
- Same font for header, line numbers, and code
- No syntax highlighting
- Minimal colors:
  - Background
  - Text
  - Line numbers

### Design principles

- Flat
- Predictable
- Screenshot-like
- Intentionally boring

If it looks like something you’d paste into Slack, GitHub, or a PR comment without thinking about it, it’s correct.

---

## Step 3: Save the image

### Filename format
```
snapshoot_YYYY-MM-DD_HH-MM-SS.png
```
### Example:
```
snapshoot_2026-01-29_14-32-08.png
```

### Save behavior

- Images are never overwritten
- Default save location:
  - Project root **or**
  - Configurable output directory

---

## Non-goals

`snapshoot.nvim` explicitly does **not**:

- Add themes
- Add syntax highlighting
- Add shadows, borders, or rounded corners
- Try to be pretty
- Try to compete with Carbon / CodeSnap

This plugin is about **accuracy**, not aesthetics.

---

## Future ideas (optional)

- Configurable output directory
- Toggle line numbers
- Clipboard copy
- Full buffer capture
- Custom keymap

---

## Philosophy

> If Neovim shows it, snapshoot captures it.

Nothing more.
