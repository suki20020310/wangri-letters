import 'package:letters_app/l10n/strings.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:archive/archive.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sqflite/sqflite.dart';

import '../models/letter.dart';

class LetterDb {
  static Database? _db;
  static late String baseDirPath;
  static late String imagesDirPath;

  static Future<void> init() async {
    final docs = await getApplicationDocumentsDirectory();
    baseDirPath = docs.path;
    imagesDirPath = p.join(baseDirPath, 'letter_images');
    await Directory(imagesDirPath).create(recursive: true);

    final dbPath = p.join(baseDirPath, 'wangri_letters.db');
    _db = await openDatabase(
      dbPath,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE letters (
            id TEXT PRIMARY KEY,
            created_at INTEGER NOT NULL,
            mood_icon TEXT NOT NULL,
            mood_text TEXT NOT NULL,
            tpl TEXT NOT NULL,
            blocks_json TEXT NOT NULL,
            kind TEXT NOT NULL DEFAULT 'letter',
            allow_random INTEGER NOT NULL DEFAULT 1,
            is_hidden INTEGER NOT NULL DEFAULT 0,
            extra_json TEXT NOT NULL DEFAULT '{}'
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute("ALTER TABLE letters ADD COLUMN kind TEXT NOT NULL DEFAULT 'letter'");
          await db.execute('ALTER TABLE letters ADD COLUMN allow_random INTEGER NOT NULL DEFAULT 1');
          await db.execute('ALTER TABLE letters ADD COLUMN is_hidden INTEGER NOT NULL DEFAULT 0');
          await db.execute("ALTER TABLE letters ADD COLUMN extra_json TEXT NOT NULL DEFAULT '{}'");
        }
      },
    );

    final countRes = await _db!.rawQuery('SELECT COUNT(*) AS c FROM letters');
    final count = (countRes.first['c'] as int?) ?? 0;
    if (count == 0) {
      await _seedSamples();
    }
  }

  static Future<String> _ensureAssetImage(String assetFileName, String targetName) async {
    final target = File(p.join(imagesDirPath, targetName));
    if (!await target.exists()) {
      final data = await rootBundle.load('assets/images/$assetFileName');
      await target.writeAsBytes(data.buffer.asUint8List(), flush: true);
    }
    return targetName;
  }

  static Future<void> _seedSamples() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    const day = 86400000;
    await _ensureAssetImage('paper_cloud.jpg', 'seed_paper_cloud.jpg');
    await _ensureAssetImage('paper_snow.jpg', 'seed_paper_snow.jpg');
    await _ensureAssetImage('paper_window.jpg', 'seed_paper_window.jpg');

    final seeds = <Letter>[
      Letter(
        id: 'seed_1', createdAt: now - 18 * day, moodIcon: '☕', moodText: '暖', tpl: 'cream',
        blocks: [
          LetterBlock(type: 'text', content: Lang.isEn ? "The temperature dropped in my town today, and the wind sneaking into my collar finally made winter feel real." : "今天西安降温了，风从领口钻进来的时候，才真切地觉得冬天到了。"),
          LetterBlock(type: 'text', content: Lang.isEn ? "I made a cup of hot tea tonight and wanted to leave a note for my future self: don't keep your strings wound so tight. You've grown calmer than six months ago. Take it slow — days are lived one by one. ☕" : "晚上回来泡了杯热茶，突然很想给以后的自己留几句话：别总把弦绷得那么紧，你已经比半年前从容多了。慢慢来，日子是一天一天过出来的。☕"),
        ],
      ),
      Letter(
        id: 'seed_2', createdAt: now - 46 * day, moodIcon: '🌙', moodText: '夜', tpl: 'snowCard',
        blocks: [
          LetterBlock(type: 'text', content: Lang.isEn ? "Seeing this street of warm lights reminds me of that first winter night." : "翻到这张图的时候想起刚入冬那晚，街上刚亮起暖黄色的灯。"),
          LetterBlock(type: 'image', content: 'seed_paper_snow.jpg'),
          LetterBlock(type: 'text', content: Lang.isEn ? "If you're anxious about something when you open this letter, put the phone down and drink some warm water first. Whatever it is can wait until you've slept on it. 🌙" : "如果你拆到这封信的时候，正为什么事焦虑，就先放下手机去喝口热水吧。天大的事，睡一觉、明天再拆它也不迟。🌙"),
        ],
      ),
      Letter(
        id: 'seed_3', createdAt: now - 128 * day, moodIcon: '☀️', moodText: '晴', tpl: 'cloudCard',
        blocks: [
          LetterBlock(type: 'text', content: Lang.isEn ? "I went for a walk on an early summer evening, and the clouds were huge — like freshly fluffed cotton." : "初夏傍晚出去走了走，云大得不像话，像一团团刚弹好的棉花。"),
          LetterBlock(type: 'image', content: 'seed_paper_cloud.jpg'),
          LetterBlock(type: 'text', content: Lang.isEn ? "I wonder what I'll be like a year from now? Maybe graduated and working somewhere I love? I hope you still keep this habit of looking up at the clouds. ✨" : "突然在想，一年后的我会变成什么样呢？是不是已经顺利毕业，去了想去的地方上班？希望那时候的你，还能保留现在这份抬头看云的心情。✨"),
        ],
      ),
      Letter(
        id: 'seed_4', createdAt: now - 275 * day, moodIcon: '🍃', moodText: '风', tpl: 'plain',
        blocks: [
          LetterBlock(type: 'text', content: Lang.isEn ? "A small note: today I finally solved a stubborn little problem that had blocked me for ages. Pure joy. 🥹" : "无意间记一笔小事：今天下午终于把手头卡住很久的一个小问题调通了。那一瞬间的快乐特别干净，只想出去跑两圈。🥹"),
          LetterBlock(type: 'text', content: Lang.isEn ? "Writing this to remind my future self: you're not incapable — you just haven't found your way around to the answer yet. Try once more, and it might click." : "记下来是想提醒以后的自己：你不是一直不行，你只是有时候暂时还没绕到答案面前。再试一次，说不定就通了呢。"),
        ],
      ),
      Letter(
        id: 'seed_5', createdAt: now - 412 * day, moodIcon: '✨', moodText: '闪光', tpl: 'cream',
        blocks: [
          LetterBlock(type: 'text', content: Lang.isEn ? "Written on a long-ago winter day. It was cold outside and warm inside; the white roses on the windowsill were in full bloom." : "这是很久以前的一个冬天写的信。那时候窗外也很冷，屋里暖洋洋的，泡了热饮，窗台上的白玫瑰开得正好。"),
          LetterBlock(type: 'image', content: 'seed_paper_window.jpg'),
          LetterBlock(type: 'text', content: Lang.isEn ? "May the day you open this letter have a warm window of its own like this. ❤️" : "愿你打开这封信的这一天，也有这样一扇温暖的窗户。❤️"),
        ],
      ),
    ];

    final batch = _db!.batch();
    for (final l in seeds) {
      batch.insert('letters', l.toMap(), conflictAlgorithm: ConflictAlgorithm.ignore);
    }
    await batch.commit(noResult: true);
  }

  static String imageFilePath(String fileName) => p.join(imagesDirPath, fileName);

  static Future<List<Letter>> getAllLetters() async {
    final rows = await _db!.query('letters', orderBy: 'created_at DESC');
    return rows.map(Letter.fromMap).toList();
  }

  static Future<void> insertLetter(Letter l) async {
    await _db!.insert('letters', l.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<void> updateLetterVisibility(Letter l) async {
    await _db!.update(
      'letters',
      {'allow_random': l.allowRandom ? 1 : 0, 'is_hidden': l.isHidden ? 1 : 0},
      where: 'id = ?',
      whereArgs: [l.id],
    );
  }

  static Future<void> updateLetterExtra(Letter l) async {
    await _db!.update(
      'letters',
      {'extra_json': jsonEncode(l.extra)},
      where: 'id = ?',
      whereArgs: [l.id],
    );
  }

  static Future<void> deleteLetter(String id) async {
    await _db!.delete('letters', where: 'id = ?', whereArgs: [id]);
    await cleanupUnusedImages();
  }

  /// 清理磁盘上不再被任何信件或草稿引用的孤儿图片，避免空间与备份膨胀
  static Future<int> cleanupUnusedImages() async {
    final letters = await getAllLetters();
    final used = <String>{};
    for (final l in letters) {
      used.addAll(l.imageNames);
    }
    final draft = await loadDraft();
    if (draft != null) {
      final blocks = draft['blocks'];
      if (blocks is List) {
        for (final b in blocks) {
          if (b is Map && b['type'] == 'image' && b['content'] is String) {
            used.add(b['content'] as String);
          }
        }
      }
      final extraPhotos = draft['extra_photos'];
      if (extraPhotos is List) {
        for (final name in extraPhotos) {
          if (name is String) used.add(name);
        }
      }
    }
    int removed = 0;
    final imgDir = Directory(imagesDirPath);
    if (await imgDir.exists()) {
      await for (final entity in imgDir.list()) {
        if (entity is File) {
          final name = p.basename(entity.path);
          if (name.startsWith('img_') && !used.contains(name)) {
            try {
              await entity.delete();
              removed++;
            } catch (_) {}
          }
        }
      }
    }
    return removed;
  }

  static Future<String> savePickedImage(String srcPath) async {
    final rnd = Random().nextInt(999999).toString().padLeft(6, '0');
    final ext = p.extension(srcPath).toLowerCase();
    final safeExt = (ext == '.png' || ext == '.jpg' || ext == '.jpeg' || ext == '.webp') ? ext : '.jpg';
    final name = 'img_${DateTime.now().millisecondsSinceEpoch}_$rnd$safeExt';
    final dest = File(imageFilePath(name));
    await File(srcPath).copy(dest.path);
    return name;
  }

  static Future<String> saveBuiltinSticker(String assetName) async {
    final name = 'sticker_$assetName';
    return _ensureAssetImage(assetName, name);
  }

  /// 随缘抽信：只在「允许随机、未隐藏且未定时封存」的信里抽；优先满设定天数（默认 7 天）的信
  static Future<Map<String, dynamic>> pickRandomLetter({String? excludeId, int? minDays}) async {
    final settings = await loadSettings();
    final thresholdDays = minDays ?? ((settings['draw_min_days'] as num?)?.toInt() ?? 7);
    final all = await getAllLetters();
    final eligible = all.where((l) => l.isEligibleForDraw).toList();
    if (eligible.isEmpty) return {'letter': null, 'fallback': false, 'minDays': thresholdDays};

    final cutoff = DateTime.now().millisecondsSinceEpoch - thresholdDays * 86400000;
    var pool = thresholdDays <= 0
        ? List<Letter>.from(eligible)
        : eligible.where((l) => l.createdAt <= cutoff).toList();
    var fallback = false;
    if (pool.isEmpty) {
      pool = List<Letter>.from(eligible);
      fallback = true;
    }
    if (excludeId != null && pool.length > 1) {
      final filtered = pool.where((l) => l.id != excludeId).toList();
      if (filtered.isNotEmpty) pool = filtered;
    }
    final rnd = Random().nextInt(pool.length);
    return {'letter': pool[rnd], 'fallback': fallback, 'minDays': thresholdDays};
  }

  // ============ 本地草稿（draft.json） ============
  static Future<Map<String, dynamic>?> loadDraft() async {
    final f = File(p.join(baseDirPath, 'draft.json'));
    if (!await f.exists()) return null;
    try {
      final decoded = jsonDecode(await f.readAsString());
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {}
    return null;
  }

  static Future<void> saveDraft(Map<String, dynamic> draft) async {
    final f = File(p.join(baseDirPath, 'draft.json'));
    await f.writeAsString(jsonEncode(draft), flush: true);
  }

  static Future<void> clearDraft() async {
    final f = File(p.join(baseDirPath, 'draft.json'));
    if (await f.exists()) {
      try {
        await f.delete();
      } catch (_) {}
    }
  }

  // ============ 本地设置（settings.json，无额外依赖） ============
  static Future<Map<String, dynamic>> loadSettings() async {
    final defaults = <String, dynamic>{
      'mailbox_skin': 'red_postbox',
      'show_brief_on_envelope': false,
      'show_hidden': false,
      'draw_min_days': 7,
    };
    final f = File(p.join(baseDirPath, 'settings.json'));
    if (await f.exists()) {
      try {
        final decoded = jsonDecode(await f.readAsString());
        if (decoded is Map) defaults.addAll(Map<String, dynamic>.from(decoded));
      } catch (_) {}
    }
    return defaults;
  }

  static Future<void> saveSettings(Map<String, dynamic> settings) async {
    final f = File(p.join(baseDirPath, 'settings.json'));
    await f.writeAsString(jsonEncode(settings), flush: true);
  }

  // ============ 备份与恢复 ============
  static Future<String> exportAndShareBackup() async {
    final letters = await getAllLetters();
    final payload = jsonEncode({
      'app': '往日来信',
      'version': 2,
      'exported_at': DateTime.now().toIso8601String(),
      'letters': letters.map((l) => l.toBackupJson()).toList(),
    });

    final archive = Archive();
    final jsonBytes = utf8.encode(payload);
    archive.addFile(ArchiveFile('letters.json', jsonBytes.length, jsonBytes));

    final referencedImages = <String>{};
    for (final l in letters) {
      referencedImages.addAll(l.imageNames);
    }

    final imgDir = Directory(imagesDirPath);
    if (await imgDir.exists()) {
      await for (final entity in imgDir.list()) {
        if (entity is File) {
          final name = p.basename(entity.path);
          if (!referencedImages.contains(name)) continue;
          final bytes = await entity.readAsBytes();
          archive.addFile(ArchiveFile('images/$name', bytes.length, bytes));
        }
      }
    }

    final zipData = ZipEncoder().encode(archive);
    final cacheDir = await getTemporaryDirectory();
    final now = DateTime.now();
    final stamp = '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}';
    final outFile = File(p.join(cacheDir.path, 'wangri_backup_$stamp.zip'));
    await outFile.writeAsBytes(zipData, flush: true);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(outFile.path)],
        subject: tr("往日来信备份"),
        text: tr("往日来信的全部信件与插图备份包（请妥善保存在网盘或电脑中）"),
      ),
    );
    return outFile.path;
  }

  static Future<int> importFromZipBytes(List<int> zipBytes) async {
    final archive = ZipDecoder().decodeBytes(zipBytes);
    final lettersRaw = <int>[];
    final imgFiles = <ArchiveFile>[];

    for (final file in archive.files) {
      if (!file.isFile) continue;
      if (file.name == 'letters.json') {
        lettersRaw.addAll(List<int>.from(file.content as List));
      } else if (file.name.startsWith('images/')) {
        imgFiles.add(file);
      }
    }

    if (lettersRaw.isEmpty) {
      throw FormatException(tr("压缩包里没有找到 letters.json，不是有效的往日来信备份"));
    }

    for (final f in imgFiles) {
      final name = p.basename(f.name);
      final dest = File(imageFilePath(name));
      if (!await dest.exists()) {
        await dest.writeAsBytes(List<int>.from(f.content as List), flush: true);
      }
    }

    final jsonMap = jsonDecode(utf8.decode(lettersRaw)) as Map<String, dynamic>;
    final list = (jsonMap['letters'] as List).cast<Map<String, dynamic>>();
    final existing = (await getAllLetters()).map((e) => e.id).toSet();

    int added = 0;
    final batch = _db!.batch();
    for (final item in list) {
      final letter = Letter.fromBackupJson(item);
      if (!existing.contains(letter.id)) {
        batch.insert('letters', letter.toMap());
        added++;
      }
    }
    await batch.commit(noResult: true);
    return added;
  }
}
