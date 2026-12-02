# Contributing to Wave

Thank you for helping improve Wave! We welcome bug fixes, tests, docs, and features.

## Code of Conduct

Participation is governed by the [Code of Conduct](CODE_OF_CONDUCT.md). Report issues to [darkmoonight2022@gmail.com](mailto:darkmoonight2022@gmail.com).

## Setup

**Requirements:** Flutter 3.50+, Dart 3.14+ (`pubspec.yaml`)

```bash
git clone https://github.com/darkmoonight/Wave.git && cd Wave
flutter pub get
dart run slang
dart run build_runner build
flutter run
```

**Project layout:**

| Layer | Path | Rules |
|-------|------|--------|
| Domain | `lib/domain/` | Entities and repository interfaces. No Flutter UI, no Isar models. |
| Data | `lib/data/` | Isar collections, mappers, API clients, repository implementations. |
| Features | `lib/features/` | Screens and Riverpod notifiers. Import domain + core DI; do not import `app/` or Isar models. |
| Core | `lib/core/` | Theme, audio engines, network, shared widgets, DI stubs. No `package:wave/app`. |
| App | `lib/app/` | Bootstrap, concrete provider overrides, router. |

**Tests** live under `test/` and mirror `lib/` (`core/`, `data/`, `features/`, `i18n/`, `helpers/`).

**Codegen** (after model or i18n changes):

```bash
dart run slang
dart run build_runner build
```

When adding translations, edit `assets/i18n/en-US.i18n.json` and `assets/i18n/ru-RU.i18n.json`, then run `dart run slang`. Keep both locales in sync.

## Pull requests

1. Fork, branch from `main`, make focused changes.
2. Run checks (below) and add tests when behavior changes.
3. Open a PR with a clear title and short description of *why*.
4. For larger work, check [existing issues](https://github.com/darkmoonight/Wave/issues) first.

**Standards:** match existing style (Riverpod 3, feature folders, `material_ui`), keep diffs small, fix new `flutter analyze` warnings. Prefer Iconsax for new icons. Guard async UI handlers with `runGuarded` / `unawaitedGuarded`.

## Checks before submit

```bash
flutter analyze
dart format --output=none --set-exit-if-changed .
dart run slang
dart run build_runner build
flutter test
```

Tests live in `test/`. Helpers and fakes: `test/helpers/`.

## Known package risks (do not migrate casually)

| Package | Risk | Guidance |
|---------|------|----------|
| `isar_community` | Community fork of unmaintained Isar; schema/migration risk | Stick until a clear successor (e.g. Drift/ObjectBox) is chosen |
| `material_ui` | App UI kit; some packages still pull `flutter/material` | Prefer `material_ui` imports in app code |
| `line_awesome_flutter` | Overlaps Iconsax usage | Prefer Iconsax for new icons |

## Documentation

- [README.md](README.md) / [README_RU.md](README_RU.md) — user-facing overview (keep short; sync both languages)
- [CONTRIBUTING.md](CONTRIBUTING.md) — this file
- [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) — community standards

## Issues

Open a [GitHub issue](https://github.com/darkmoonight/Wave/issues) with version, platform, and steps to reproduce.

## License

Contributions are licensed under the [MIT License](LICENSE).
