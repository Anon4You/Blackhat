# BlackHat

<p align="center"><img src="bh.jpeg" alt="BlackHat" width="340"/></p>

A terminal course index for Termux and desktop Linux. BlackHat keeps a curated list of hacking and security course collections in one paged menu, opens them in your browser, and audits every link before it is shown.

[![Shell](https://img.shields.io/badge/shell-bash-4eaa25?logo=gnubash&logoColor=white)](#)
[![Platform](https://img.shields.io/badge/platform-Termux%20%7C%20Linux-blue?logo=linux&logoColor=white)](#)
[![License](https://img.shields.io/badge/license-MIT-brightgreen)](LICENSE)

## Features

- **Paged menu** — categories and courses numbered, 10 items per page (`n` / `p`)
- **Search** — type any word at the prompt to filter across all categories
- **Recents** — last 20 opened courses, most recent first
- **Live link audit** — walks the whole Mega share tree; dead, blocked and empty shares are flagged or rejected
- **Mirror fallback** — one course can hold several URLs; the first live mirror is opened
- **Health cache** — tags `[dead]` `[empty]` `[blocked]` straight in the menu; `r` refreshes
- **User links** — add your own courses in a TSV file or via `--add`, no script edits
- **Spinner feedback** — 2s boot splash and an opening spinner; random security quote on exit

## Requirements

One bash script. Needs `bash`, `curl`, `awk` and `grep` — all preinstalled on Termux except `curl`.

```bash
pkg install curl        # Termux
```

## Installation

### TermuxVoid (recommended)

The old `alienkrishn` repository is archived; everything has moved to **[TermuxVoid](https://termuxvoid.github.io/)**.

APT / dpkg Termux:

```bash
curl -fsSL https://v.gd/termuxvoid_apt | bash
pkg update
pkg install blackhat
```

Full Pacman Termux:

```bash
curl -fsSL https://v.gd/termuxvoid_pacman | bash
pacman -Syu
pacman -S blackhat
```

### Single file — no clone

Drop the script straight into your PATH and run it:

```bash
# Termux
curl -fsSL https://raw.githubusercontent.com/Anon4You/Blackhat/main/BlackHat.sh -o "$PREFIX/bin/blackhat"
chmod +x "$PREFIX/bin/blackhat"

# Linux desktop
sudo curl -fsSL https://raw.githubusercontent.com/Anon4You/Blackhat/main/BlackHat.sh -o /usr/local/bin/blackhat
sudo chmod +x /usr/local/bin/blackhat
```

Then run:

```bash
blackhat
```

## Usage

```bash
blackhat                         # interactive menu
blackhat --list                  # flat table of all entries
blackhat --check                 # deep-audit every link, refresh health cache
blackhat --add "CAT|LABEL|URL"   # audit, then save to your links file
```

### Menu keys

| Key | Action |
| --- | --- |
| `1`–`N` | Open a category or course |
| any word | Search categories and courses (case-insensitive) |
| `R` | Recents |
| `r` | Re-check all links and refresh the health cache |
| `n` / `p` | Next / previous page (>10 items) |
| `0` / `b` | Back |
| `q` | Quit (prints a random quote) |

### Link states

| State | Meaning |
| --- | --- |
| `LIVE` | Share responds and its tree contains files |
| `EMPTY` | Share responds but has 0 files — directory shell only |
| `DEAD` | Mega answers `-9` / HTTP 404 — deleted |
| `BLOCKED` | Mega answers `-16` / HTTP 403 — blocked by the host |

The menu labels `LIVE` entries with file count and total size. The first `--check` or launch with no cache walks the full tree once; after that the result is cached until you run `r` or `--check`.

## Adding your own links

Append a row to `~/.config/blackhat/links.tsv`, or use `--add` (which refuses dead or empty shares):

```bash
blackhat --add "MY CATEGORY|Course name|https://mega.nz/folder/ID#KEY"
```

`links.tsv` format — one entry per line, mirrors joined with `;`:

```text
CATEGORY|LABEL|https://mega.nz/folder/ID#KEY
CATEGORY|LABEL|https://url1;https://url2
```

Lines starting with `#` are ignored. Duplicate categories merge into the existing menu.

## Files

| Path | Purpose |
| --- | --- |
| `~/.config/blackhat/links.tsv` | Your added links (created by `--add`) |
| `~/.cache/blackhat/health` | Cached link states |
| `~/.blackhat_recent` | Last 20 opened courses |

## Credits

- [Alienkrishn](https://github.com/Anon4You) — original BlackHat
- [TermuxVoid](https://termuxvoid.github.io/) — repository hosting the `blackhat` package

## License

[MIT](LICENSE)
