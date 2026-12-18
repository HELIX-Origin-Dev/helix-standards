---
title: "The Standards TUI"
description: "The three-pane console browser for the HELIX Standards catalog — layout, keybindings, and headless modes."
slug: "getting-started/tui"
category: "Getting Started"
weight: 2
---

The Standards TUI is a **live catalog browser**, not a menu wrapper: it
renders the standards catalog (rules, skills, agent integrations,
templates, docs) in the standard three-pane design, with the OS default
handler opening the selected file.

```bash
pwsh -File tools/app.ps1            # interactive browser
pwsh -File tools/app.ps1 -List      # headless catalog (add -Json / -Category / -Search)
pwsh -File tools/app.ps1 -Version   # print the plugin version
```

## Layout

![HELIX Standards TUI — three-pane catalog browser](/assets/img/tui-preview.png)

- **Title bar:** a full-width rounded bar with `HS TUI v<version> - dashboard` (left) and `PS x.y | READY` on the right.
- **ACTIONS pane:** the catalog categories with item counts — actions only. Oversized lists page by viewport rows (`Left`/`Right` or `PgUp`/`PgDn` jump one page).
- **DETAILS & STATUS:** catalog totals and the selected category on the dashboard; in a list it shows the highlighted item's path and a live file preview.
- **CONSOLE pane:** the browser's own log lines (opens, searches, filters).
- **Hint bar:** a framed bar with segmented `[Key] Label` hints for the current view.

Frames draw once per view and size; navigation rewrites only changed
interior rows, text is inset 1 from every border, the cursor is hidden
while the TUI runs, and the window is never auto-maximized.

## Keybindings

| Key | Dashboard | Category list |
| --- | --- | --- |
| `Up` / `Down` | Move the category cursor | Move the item cursor |
| `PgUp` / `PgDn` or `Left` / `Right` | Jump one page | Jump one page |
| `Home` / `End` | First / last category | First / last item |
| `Enter` | Open the category | Open the file with the OS default app |
| `/` | Search all items | Filter items by title/path |
| `Esc` | Quit | Back to Dashboard |
| `Q` | Quit | — |

## Headless modes

For scripts and CI, the same catalog is available without the TUI:
`-List` prints it grouped by category (add `-Category <id>` or
`-Search <text>` to filter), `-Json` emits structured output, and
`-Version` prints the `plugin.json` version.
