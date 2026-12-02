<div align='center'>
    <img src='/readme/icon.png' width='150'/>
    <h1>Wave</h1>
    <p><strong>Локальная музыка, интернет-радио и FM — один плеер на Flutter</strong></p>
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
    Сканирование библиотеки, Radio Browser, FM со стрим-fallback, Audius, Material You — офлайн там, где это важно.
</p>

---

## Возможности

- **Библиотека** — сканирование папок, альбомы / исполнители / жанры / плейлисты, избранное, поиск
- **Радио** — [Radio Browser](https://www.radio-browser.info/): топ / рядом / страны / языки / теги, свои станции, избранное
- **FM** — аппаратный тюнер при наличии, пресеты, RDS, привязка интернет-стрима как запасного источника
- **Онлайн** — Audius: тренды, альбомы и жанры
- **Плеер** — очередь, gapless / crossfade, эквалайзер (Android), таймер сна, история, управление с экрана блокировки / уведомления
- **Оформление** — Material You, AMOLED, светлая / тёмная / системная тема, шрифты и палитры
- **Локализация** — английский и русский (slang)

---

## Загрузка

APK и другие сборки: [Releases](https://github.com/darkmoonight/Wave/releases/latest)

---

## Сборка

**Требования:** Flutter 3.50+, Dart 3.14+ (см. `pubspec.yaml`)

```bash
git clone https://github.com/darkmoonight/Wave.git && cd Wave
flutter pub get
dart run slang
dart run build_runner build
flutter run
```

**Стек:** Flutter, Riverpod 3, Go Router, Isar Community, just_audio, audio_service, Dio, slang, material_ui.

**Архитектура:** Clean Architecture — `lib/domain`, `lib/data`, `lib/core`, `lib/features`, `lib/app`. Воспроизведение: `PlayableSource` → `WaveAudioHandler` → `StreamEngine` / FM.

**Тесты:** `flutter test` и `flutter analyze`. Структура `test/` повторяет `lib/`. Подробности в [CONTRIBUTING.md](./CONTRIBUTING.md).

---

## Источники данных

- Локальные файлы через сканирование папок (без облачного аккаунта)
- [Radio Browser](https://api.radio-browser.info/) — открытый каталог радиостанций
- [Audius](https://audius.co/) — открытый API стриминга музыки

---

## Участие

См. [CONTRIBUTING.md](./CONTRIBUTING.md). Баги и идеи: [GitHub issues](https://github.com/darkmoonight/Wave/issues).

---

## Поддержка

[![ЮMoney](https://img.shields.io/badge/ЮMoney-violet?style=for-the-badge)](https://yoomoney.ru/to/4100117672775961)

---

## Лицензия

[MIT License](./LICENSE)

---

## Участники

<a href='https://github.com/darkmoonight/Wave/graphs/contributors'>
    <img src='https://contrib.rocks/image?repo=darkmoonight/Wave'/>
</a>

---

<p align='center'>
    Сделано с любовью на Flutter
</p>
