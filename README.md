<div align='center'>
    <img src='/readme/icon.png' width='150'/>
    <h1>Wave</h1>
    <p><strong>Local music, internet radio, and FM — in one Flutter player</strong></p>
</div>

<p align='center'>
    <a href='README.md'>English</a> • <a href='README_RU.md'>Русский</a>
</p>

<p align='center'>
    <a href='https://github.com/darkmoonight/Wave/stargazers'><img alt='Stars' src='https://img.shields.io/github/stars/darkmoonight/Wave?color=ABACD3'/></a>
    <a href='https://github.com/darkmoonight/Wave/forks'><img alt='Forks' src='https://img.shields.io/github/forks/darkmoonight/Wave?color=ABACD3'/></a>
    <a href='https://github.com/darkmoonight/Wave/releases/latest'><img alt='Downloads' src='https://img.shields.io/github/downloads/darkmoonight/Wave/total?color=ABACD3&logo=github&logoColor=white'/></a>
    <a href='https://github.com/darkmoonight/Wave/releases'><img alt='GitHub release' src='https://img.shields.io/github/v/release/darkmoonight/Wave?color=ABACD3&logo=flutter&logoColor=white'/></a>
    <a href='https://github.com/darkmoonight/Wave/blob/main/LICENSE'><img alt='License' src='https://img.shields.io/github/license/darkmoonight/Wave?color=ABACD3&logo=open-source-initiative&logoColor=white'/></a>
</p>

<p align='center'>
    Library scanning, Radio Browser, FM with stream fallback, Audius, Material You — offline-first where it matters.
</p>

---

## Features

- **Library** — scan folders, albums / artists / genres / playlists, favorites, search
- **Radio** — [Radio Browser](https://www.radio-browser.info/) top / nearby / countries / languages / tags, custom stations, favorites
- **FM** — hardware tuner when available, presets, RDS, bind an internet stream as fallback
- **Online** — Audius trending, albums, and genres
- **Player** — queue, gapless / crossfade, equalizer (Android), sleep timer, history, lock-screen / notification controls
- **Design** — Material You, AMOLED, light / dark / system, custom fonts and accent palettes
- **Localization** — English and Russian (slang)

---

## Download

APK and other builds: [Releases](https://github.com/darkmoonight/Wave/releases/latest)

---

## Build

**Requirements:** Flutter 3.50+, Dart 3.14+ (see `pubspec.yaml`)

```bash
git clone https://github.com/darkmoonight/Wave.git && cd Wave
flutter pub get
dart run slang
dart run build_runner build
flutter run
```

**Stack:** Flutter, Riverpod 3, Go Router, Isar Community, just_audio, audio_service, Dio, slang, material_ui.

**Architecture:** Clean layers — `lib/domain`, `lib/data`, `lib/core`, `lib/features`, `lib/app`. Playback goes through `PlayableSource` → `WaveAudioHandler` → `StreamEngine` / FM path.

**Tests:** run `flutter test` and `flutter analyze`. Layout under `test/` mirrors `lib/`. Details in [CONTRIBUTING.md](./CONTRIBUTING.md).

---

## Data Sources

- Local files via folder scan (no cloud account required)
- [Radio Browser](https://api.radio-browser.info/) — free community radio directory
- [Audius](https://audius.co/) — open music streaming API

---

## Contributing

See [CONTRIBUTING.md](./CONTRIBUTING.md). Bug reports and feature requests: [GitHub issues](https://github.com/darkmoonight/Wave/issues).

---

## Support

[![ЮMoney](https://img.shields.io/badge/ЮMoney-violet?style=for-the-badge)](https://yoomoney.ru/to/4100117672775961)

---

## License

[MIT License](./LICENSE)

---

## Contributors

<a href='https://github.com/darkmoonight/Wave/graphs/contributors'>
    <img src='https://contrib.rocks/image?repo=darkmoonight/Wave'/>
</a>

---

<p align='center'>
    Made with love using Flutter
</p>
