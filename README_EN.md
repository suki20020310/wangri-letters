> 📖 This is the standalone English README. For the full bilingual page, see [README.md](README.md).

# Dear Yesterday · 往日来信 (WangRi Letters)

> **In an atomized world, everyone deserves a quiet space to talk with themselves — and to draw strength from time.**
> Write a letter to your past or future self, and meet who you used to be on an ordinary day.

![Interface preview](docs/screenshots/preview.jpg)

---

## Why this app?

When we feel lonely, tired, or overwhelmed by feelings we cannot quite name, **writing a long diary entry is often the last thing we have energy for**.
Yet the person you were a few months ago might be the one who understands your journey best.

*Dear Yesterday* is a small, quiet Android app built around that idea:

- **No forced writing**: Write words, attach photos, or simply **draw an inspiration card** or **tap a few "strange feeling" tags** (like *"like a sun-dried quilt"* or *"like lukewarm water"*). **You can seal and send a letter with zero words.**
- **Let time keep it**: Letters older than 7 days enter the **Random Letter** pool (the minimum age is adjustable). Or seal a letter for a specific date in the future. One day you tap the wax seal and meet your past self again.
- **Truly private**: The app **does not have `INTERNET` permission**. Android blocks it from accessing the network at the system level. Every word and photo stays on your phone. No accounts, no servers, no tracking.

If it can offer a little company to someone feeling lonely, and help someone live their ordinary days a bit more gently, it has done its job.

---

## ✨ Features

- **Three gentle ways to record**
  - ✍️ **Write**: Mixed text and photo blocks, multi-select from gallery, emoji palette, mood badges, and 8 stationery styles (plain tinted papers, postcard-top illustrations, and full-bleed illustration veils).
  - 🃏 **Draw a card**: 30 gentle, hand-written prompt cards with a card-draw animation. Ready to send as drawn, with or without an extra note.
  - 🫧 **Feelings**: 40 poetic metaphor tags (also in Chinese, so non-native speakers can explore both!) with a one-tap random combination and photo attachment.
- **Ritual & Reunion**
  - **Sealing ritual animation**: Fold the letter → slide into an envelope → stamp the red wax seal → fly into your postbox.
  - **Random Letter (Unseal)**: Wax seal cracks apart, the flap opens in 3D, and the text fades in line by line like ink appearing, with a timestamp like *"Written 128 days ago · a summer night"*.
  - **Timed Letters & Time Replies**: Lock a letter until a future date (not even random draws can open it early), and leave a reply note to your past self at the end of the letter.
- **Your Mailbox**
  - **4 hand-drawn vector mailbox skins** (Classic Red Postbox, Cream Oak Mailbox, Forest Green Tin Postbox, Sakura Pink Iron Mailbox).
  - **Language switch**: Follows system language by default (Chinese or English); can also be switched manually anytime in **Mailbox → ⚙️ → Language**.
  - **Search & Filters** (by kind, starred, locked, has photos), **Starred favorites**, per-letter **"not for random draws"** and **"Hide this letter"** controls, and a **Sealed Envelope mode** (only stamps, postmarks and dates on the outside — no content preview).
  - Pinch-to-zoom photo preview.
- **Data Safety & Continuity**
  - **Auto-saved drafts**: Leave halfway and come back — your unfinished letter is still there.
  - Local **SQLite** storage (`sqflite`) + private-directory photo storage.
  - One-tap **`.zip` backup export** (JSON text + original image files) via the system share sheet, and **merge restore** that never overwrites existing letters, plus automatic cleanup of orphaned images.

---

## 📱 Install (Android)

- **Requirement**: Android 7.0 (API 24) or newer.
- **Download**: Grab the latest `APK` from the [**Releases page**](https://github.com/suki20020310/wangri-letters/releases/latest).
  - It is signed with a personal developer certificate. If Android warns about "installing unknown apps", allow installation for your browser or file manager when prompted.
- **Permissions**: Only `CAMERA` (asked by the OS only when you tap the camera button; optional — gallery insertion works without it). **No `INTERNET` permission.**
- **Backup reminder**: Because everything is stored locally, **uninstalling the app deletes its data**. Please use **Mailbox → ⚙️ → Export backup** regularly to save the `.zip` file to your cloud drive or computer.

## 🛠️ Build from Source & Tests

Built with **Flutter (stable)** and Dart. Zero backend services required.

```bash
cd app
flutter pub get
flutter test                    # Unit tests (serialization, backup compatibility, random pool rules)
# After adding your own key.properties (see below):
flutter build apk --release
# Smaller APK for modern phones (~25MB):
flutter build apk --release --target-platform android-arm64
```

### Signing Configuration

Private keys are **never** committed (`key.properties` and `*.keystore` are excluded by `.gitignore`). Create your own keystore and place a `key.properties` file in `app/android/`:

```properties
storePassword=your_password
keyPassword=your_password
keyAlias=your_alias
storeFile=path/to/your-keystore.jks (use forward slashes)
```

Notes on Maven mirrors, Windows build fixes, and dependency versions are in [`docs/BUILD_NOTES.md`](docs/BUILD_NOTES.md) (in Chinese). Roadmap and planned visual polish are in [`docs/ROADMAP.md`](docs/ROADMAP.md).

---

## 🧱 Tech Stack

- **Framework**: Flutter + Dart (custom `CustomPainter` envelopes, mailboxes, wax seals and animations; lightweight built-in bilingual `tr()` / `trp()` string engine with zero extra i18n packages)
- **Local Storage**: `sqflite` (SQLite with `onUpgrade` migrations) + `path_provider`
- **Platform Integrations**: `image_picker`, `archive`, `share_plus`, `file_picker`

## 📄 License & Credits

- **Source code**: [GPL-3.0](LICENSE). You are free to use, study, modify and redistribute it, provided derivative works are also distributed under GPL-3.0 as free software.
- **Font**: The bundled *LXGW WenKai Lite* font is licensed under the **SIL Open Font License 1.1**. Full text: [`licenses/LXGWWenKai_OFL.txt`](licenses/LXGWWenKai_OFL.txt). Many thanks to the font author.
- **Built-in illustrations**: The stationery illustrations in `app/assets/images/` were generated locally by the author using an image-generation model (**pure scenery / still life, no characters or third-party IP**) for non-commercial use within this app.

---

If this quiet little corner helps you spend a moment with yourself on a lonely night, it has done what it was made for.
