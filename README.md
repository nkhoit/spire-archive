# Spire Archive

The complete database for [Slay the Spire](https://store.steampowered.com/app/646570/Slay_the_Spire/) and [Slay the Spire 2](https://store.steampowered.com/app/2868840/Slay_the_Spire_2/) — cards, relics, potions, characters, monsters, events, buffs & debuffs, enchantments, and keywords. All data parsed directly from game files, available in 13 languages.

**Live site:** [spire-archive.com](https://spire-archive.com)

## What's in here

- **Spire 1**: 361 cards, 181 relics, 42 potions, 4 characters, 66 monsters, 52 events, 146 effects
- **Spire 2**: 577 cards, 289 relics, 5 characters, enchantments, and more — parsed from game files (Early Access)
- **CSS card renderer**: Pure HTML/CSS card rendering that closely matches the in-game look
- **13 languages**: English, German, Spanish, French, Italian, Japanese, Korean, Polish, Portuguese, Russian, Thai, Turkish, Chinese
- **JSON API**: Filterable, localized endpoints for all game data — [interactive docs](https://spire-archive.com/api-docs)

## Stack

- **Astro** SSR with `@astrojs/node` adapter
- **React** islands for interactive components (explorers, CSS card renderer, filters)
- **Tailwind CSS v4**
- **Cloudflare** proxy + Azure Container Apps

## Local dev

```bash
npm install
npm run dev
# http://localhost:4321
```

## Data pipeline

Parsers in `parsers/` extract and transform game data from source files:

- **STS1**: Parsed from the game JAR (`parsers/sts1/`)
- **STS2**: Extracted from PCK game files + decompiled C# source (`parsers/sts2/`)

Output lands in `data/` as JSON, which the site reads at runtime.

```bash
# Re-run STS2 pipeline (after parser changes)
bash parsers/sts2/update.sh

# Validate API output against source data (all entities × 13 locales)
python3 parsers/validate.py --game sts2 --all-langs
```

See [`parsers/README.md`](parsers/README.md) for the full layout and workflow.

## API

All endpoints support `lang` for localization (default: `en`). Namespaced by game.

| Endpoint | Filters |
|----------|---------|
| `GET /api/{game}/cards` | `q`, `color`, `type`, `rarity`, `cost`, `lang`, `offset`, `limit` |
| `GET /api/{game}/relics` | `q`, `tier`, `color`, `lang`, `offset`, `limit` |
| `GET /api/{game}/potions` | `q`, `rarity`, `lang`, `offset`, `limit` |
| `GET /api/{game}/monsters` | `q`, `act`, `type`, `lang`, `offset`, `limit` |
| `GET /api/{game}/events` | `q`, `act`, `lang`, `offset`, `limit` |
| `GET /api/{game}/effects` | `q`, `type`, `lang`, `offset`, `limit` |
| `GET /api/{game}/search` | `q`, `lang`, `limit` |
| `GET /api/sts1/stats` | `character`, `ascension`, `period` |
| `GET /api/sts1/mods` | |

STS2 also has: `/api/sts2/enchantments`

On STS1, `cards`, `relics`, `potions`, `monsters` and `events` take `mods=a,b` to include those mods. Without it they return base-game content only.

Detail: `GET /api/{game}/{resource}/:id?lang=ja`

Modded content (`data/mods/`) keeps each mod's own license: Downfall is from [DownfallSTS](https://github.com/mikemayhemdev/DownfallSTS), MIT, © 2019 The Evil Gang. See `docs/mods.md` and `docs/stats.md`.

## Deployment

A push to `main` builds `ghcr.io/nkhoit/spire-archive` with the workflow's package token. The full commit tag resolves to a digest. Both staging and production deploy that same digest behind Cloudflare. Staging must pass the Playwright suite first. A failure restores the previous image, so retain earlier digests. Run `bash infra/deploy.sh` to run the same pipeline manually.

The workflow checks the pre-provisioned package visibility before upload. For a deliberately public package, set the repository variable `GHCR_IMAGE_VISIBILITY` to `public`; staging and production must be able to pull anonymously. Otherwise the workflow requires a private package and `GHCR_PULL_TOKEN` (a classic token with `read:packages` for the pull user). Never use a short-lived workflow token as the Azure registry credential. `infra/main.bicep` manages the environment and logs, not a registry. Existing app names, domains, and the `AZURE_CREDENTIALS` login are unchanged.