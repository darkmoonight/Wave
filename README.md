# Wave

Local music, internet radio, and FM player for Flutter.

## Architecture

Clean Architecture layers mirrored from Rain:

- `lib/core` — theme, DI, navigation, audio engines, bootstrap
- `lib/domain` — entities and repository interfaces
- `lib/data` — Isar models, API stubs, repository implementations
- `lib/features` — UI by feature (shell, library, radio, fm, online, player, settings)

Playback is unified via `PlayableSource` and routed through `WaveAudioHandler`
to either `StreamEngine` (just_audio) or `FmEngine` (native Android FM channel).

## Stage 1 (current)

Scaffold with theming, onboarding, 4-tab shell, mini player, now playing,
audio interfaces, Isar schemas, and MusicProvider / FM stubs.

## Run

```bash
flutter pub get
dart run slang
dart run build_runner build
flutter run
```
