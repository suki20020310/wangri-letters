<h3 align="center">🇬🇧 <a href="#english">Read in English</a> &nbsp;·&nbsp; <a href="#chinese">中文介绍</a> 🇨🇳</h3>

> 📦 **下载安装 / Download APK**： [**最新版本 Latest Release**](https://github.com/suki20020310/wangri-letters/releases/latest)

---

<a id="chinese"></a>

# 往日来信 · WangRi Letters

> **在原子化的社会里，鼓励每个人安静地和自己对话，从自我与时光中汲取力量。**
> 写给过去与未来的自己，在随机的一天与曾经的自己重逢。

> 📦 **直接下载安装**：点击 [**最新 Release 下载 APK**](https://github.com/suki20020310/wangri-letters/releases/latest) （GitHub 仓库：https://github.com/suki20020310/wangri-letters ）

![界面预览](docs/screenshots/preview.jpg)

---

## 为什么做这个 App

人孤独、疲惫或者情绪说不清的时候，往往**最没有力气写一篇长篇日记**。
而几个月前的那个你，可能是这个世界上最懂你走过什么路的人。

所以「往日来信」想做一件简单、纯粹的事：

- **不强迫写字**：你可以打字、贴照片，也可以只抽一张温柔的小灵感卡，或者点几个「奇怪的感觉」标签（比如「像晒过的棉被」「像温掉的白开水」），**一个字不写也能封好寄出**。
- **交给时间保管**：写满 7 天的信会进入「随缘拆信」的随机池；也可以把信封存到未来某个特定的日子再拆开。某天点一下火漆印，和过去那个认真生活的自己重逢。
- **绝对私密**：它**没有 `INTERNET` 联网权限**。安卓系统在底层禁止它访问网络，你写的每一个字、每一段时光回信、每一张照片都只存在你的手机里。它不属于任何服务器，只属于你。

希望能给孤独的人一点陪伴，帮你把普通的日子过得更认真一点。

---

## ✨ 功能一览

- **三种轻松的记录方式**
  - ✍️ **写信**：多段文字与图片自由混排、相册多选插图、emoji 表情、心情小戳、8 款信纸（纯色信笺 / 明信片插画头图 / 插画白纱底纹）。
  - 🃏 **抽张卡**：内置 30 张温柔灵感卡，抽卡换卡动画，不写附言也能直接寄出。
  - 🫧 **奇怪的感觉**：38 个诗意比喻标签云，一键随机组合，贴张随手拍的照片就能存下情绪。
- **仪式感与重逢玩法**
  - **寄信仪式动画**：信纸折起 → 装入信封 → 盖上专属火漆印 → 飞入邮筒。
  - **随缘拆信**：火漆裂开、3D 翻盖弹开、正文逐段墨迹浮现；顶部显示「写于 N 天前 · 那个冬天的夜晚」。
  - **未来定时信 / 时光回信**：可把信设定在未来某个日子解锁，不到时间只看得到信封；也支持写下回信，完成一场跨时间的自我对话。
- **我的邮箱与自选邮筒**
  - 内置 **4 款矢量邮筒皮肤**（复古红邮筒、奶油白橡木信箱、森系绿铁皮邮筒、樱花粉铁艺邮箱）自由切换。
  - 支持**搜索与阶段/标签筛选**、**星标收藏**、单封信「**不参与随机拆（封存）**」或「**藏起来**」；支持「封口模式（信封外只看得到邮票与日期，不露摘要）」。
  - 正文图片点击支持**缩放预览**。
- **稳稳的数据安全与体验细节**
  - **草稿自动保存**：写到一半退出或切走，回来草稿还在，不怕白写。
  - 本地 SQLite 存储 + 原图存私有目录；一键导出 **`.zip` 完整备份包**（文字 JSON + 图片原文件）并通过系统分享保存到网盘/电脑；换机可**合并恢复**（绝不覆盖已有信件），并自动清理无引用的孤儿图片、精简备份体积。

---

## 📱 安装与使用（Android）

- **系统要求**：Android 7.0（API 24）及以上。
- **安装方式**：在本仓库 **Releases** 页面下载 `APK` 直接安装（个人独立签名包，安装时按系统提示允许「安装未知来源应用」即可）。
- **权限说明**：仅声明 `CAMERA` 权限用于你主动点击拍照（首次拍照时系统弹窗询问，可拒绝，拒绝后仍可从相册插图）。**不声明 `INTERNET` 权限**。
- **关于备份**：纯本地 App 卸载后本地数据会被清空！请务必定期在「我的邮箱 → ⚙️」里点「**导出备份包**」保存 `.zip` 文件。

## 🛠️ 从源码构建与测试

项目使用 **Flutter（stable）** 开发，无任何后端服务。

```bash
cd app
flutter pub get
flutter test                    # 运行单元测试（模型序列化、备份兼容与随机池规则）
# 配置签名（见下）后编译 release APK：
flutter build apk --release
# 若只想打现代手机通用的 arm64 包体以减小体积（约 25MB）：
flutter build apk --release --target-platform android-arm64
```

### 签名配置

仓库**不包含任何私钥**（`key.properties` 与 `*.keystore` 已被 `.gitignore` 排除）。自行编译 `release` 包前，请在 `app/android/` 下生成自己的 keystore 并新建 `key.properties`：

```properties
storePassword=你的密码
keyPassword=你的密码
keyAlias=你的别名
storeFile=你的keystore路径（正斜杠）
```

更多国内构建镜像加速与常见报错说明见 [`docs/BUILD_NOTES.md`](docs/BUILD_NOTES.md)，后续美术精修与功能计划见 [`docs/ROADMAP.md`](docs/ROADMAP.md)。

---

## 🧱 技术栈

- **框架**：Flutter + Dart（自绘 `CustomPainter` 矢量信封/邮筒/火漆与动画）
- **本地存储**：`sqflite`（SQLite + `onUpgrade` 版本迁移）+ `path_provider`
- **系统能力**：`image_picker`、`archive`、`share_plus`、`file_picker`

## 📄 许可证与素材声明

- **代码许可证**：[GPL-3.0](LICENSE)。你可以自由使用、研究、修改和再分发代码，但修改后的衍生作品在发布时也必须以 GPL-3.0 开源。
- **字体许可**：内置的「霞鹜文楷 Lite」遵循 **SIL Open Font License 1.1**，许可证原文见 [`licenses/LXGWWenKai_OFL.txt`](licenses/LXGWWenKai_OFL.txt)。
- **插画素材**：仓库内置信纸插画（`app/assets/images/`）为作者使用本地模型自行生成的**纯风景/静物插画（无人物角色）**，随本应用开源用于非商业场景；界面文案保留版权，转载请注明来源。

---

如果这个安静的角落，能让你在某天和自己好好说一会儿话，它就达到了存在的意义。



---

<a id="english"></a>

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
