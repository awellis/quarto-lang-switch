# quarto-lang-switch

A Quarto extension for adding bilingual (English/German) language switching to Quarto websites.

## Features

- Language switcher dropdown in the navbar
- Convention-based file naming (`page.qmd` + `page.de.qmd`)
- Same-page language switching
- "Translation unavailable" toast when no translation exists
- Full integration with Quarto's build system

## Installation

```bash
quarto add awellis/quarto-lang-switch
```

This will install the extension under `_extensions/lang-switch`.

### Additional Setup

Copy the R scripts to your project:

```bash
mkdir -p scripts
curl -O https://raw.githubusercontent.com/awellis/quarto-lang-switch/main/scripts/render-german.R
curl -O https://raw.githubusercontent.com/awellis/quarto-lang-switch/main/scripts/build-translations.R
mv render-german.R build-translations.R scripts/
```

Install R dependencies:

```r
install.packages(c("fs", "yaml"))
```

## Configuration

### 1. Update `_quarto.yml`

```yaml
project:
  type: website
  output-dir: docs
  post-render:
    - Rscript scripts/render-german.R
  render:
    - "*.qmd"
    - "**/*.de.qmd"

lang: en

filters:
  - lang-switch
```

### 2. Add Frontmatter to Pages

**English page (`index.qmd`):**

```yaml
---
title: "Welcome"
lang: en
translation: /de/index.html
---
```

**German page (`index.de.qmd`):**

```yaml
---
title: "Willkommen"
lang: de
translation: /index.html
---
```

## Usage

### Creating Translated Pages

1. Create a German file alongside the English file:

   ```
   about/
   ├── index.qmd        (English)
   └── index.de.qmd     (German)
   ```

2. Add `lang` and `translation` frontmatter to both files

3. Build the site:

   ```bash
   quarto render
   ```

The R script automatically moves German files to `/de/`:

| Source | Destination |
|--------|-------------|
| `docs/index.de.html` | `docs/de/index.html` |
| `docs/about/index.de.html` | `docs/de/about/index.html` |

### File Naming Convention

| English | German | English URL | German URL |
|---------|--------|-------------|------------|
| `index.qmd` | `index.de.qmd` | `/` | `/de/` |
| `about/index.qmd` | `about/index.de.qmd` | `/about/` | `/de/about/` |

## How It Works

```
┌─────────────────────────────────────────────────────────┐
│                    Build Process                         │
├─────────────────────────────────────────────────────────┤
│  1. quarto render                                        │
│     ├── Renders index.qmd → docs/index.html             │
│     ├── Renders index.de.qmd → docs/index.de.html       │
│     └── lang-switch.lua injects config into each page   │
│                                                          │
│  2. render-german.R (post-render)                        │
│     ├── Moves docs/*.de.html → docs/de/*.html           │
│     ├── Fixes relative paths for assets                 │
│     └── Translates navbar labels                        │
├─────────────────────────────────────────────────────────┤
│                    Result                                │
├─────────────────────────────────────────────────────────┤
│  docs/                                                   │
│  ├── index.html          (English)                      │
│  └── de/                                                │
│      └── index.html      (German)                       │
└─────────────────────────────────────────────────────────┘
```

## Customization

### Adding More Languages

Update `lang-switch.lua` to include additional languages:

```lua
local config_json = string.format([[
{
  "languages": [
    {"code": "en", "name": "English", "dir": "/"},
    {"code": "de", "name": "Deutsch", "dir": "/de/"},
    {"code": "fr", "name": "Français", "dir": "/fr/"}
  ]
}
]])
```

### Styling

Edit `_extensions/lang-switch/lang-switch.css` to customize the dropdown appearance.

## Example

See the [example](example/) directory for a complete working example.

## Requirements

- Quarto >= 1.3.0
- R with `fs` and `yaml` packages

## License

MIT License

## Credits

Created by Andrew Ellis.

Inspired by:
- [babelquarto](https://docs.ropensci.org/babelquarto/)
- [Multi-language Quarto - Mario Angst](https://marioangst.com/en/blog/posts/multi-language-quarto/)
