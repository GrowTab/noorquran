# Noor Al-Quran

A complete Holy Quran app built with Flutter: reader, audio recitation with casting, translations and tafsir,
prayer times with Azan notifications, Qibla, hifz tools, hadith, voice navigation and a Learn Quran section.

## Setup

    flutter pub get
    flutter run

## Release signing (Android)

Create `android/key.properties` (git-ignored) with `keyAlias`, `keyPassword`, `storeFile` and `storePassword`.
Without it, release builds are signed with the debug key.

## Azan sound

Add your own licensed Azan recording at `android/app/src/main/res/raw/azan.mp3`
(lowercase file name, no spaces). If you add or replace it after the app has already run on a device,
change `_adhanChannelId` in `lib/core/services/notification_service.dart` (e.g. `_v2`) so Android creates a new channel.

## Arabic fonts

Optionally bundle Uthmanic Hafs and Amiri under `assets/fonts/` and enable the `fonts:` block in `pubspec.yaml`.
