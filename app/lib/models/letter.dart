import 'package:letters_app/l10n/strings.dart';
import 'package:letters_app/data/cards_pool.dart';
import 'dart:convert';

class LetterReply {
  final String id;
  final int createdAt;
  final String content;

  const LetterReply({
    required this.id,
    required this.createdAt,
    required this.content,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'created_at': createdAt,
        'content': content,
      };

  factory LetterReply.fromJson(Map<String, dynamic> j) => LetterReply(
        id: (j['id'] as String?) ?? 'r_${j['created_at'] ?? 0}',
        createdAt: (j['created_at'] as num?)?.toInt() ?? 0,
        content: (j['content'] as String?) ?? '',
      );
}

class LetterBlock {
  /// 'text' 或 'image'（image 时 content 为 letter_images 目录下的文件名）
  final String type;
  final String content;

  const LetterBlock({required this.type, required this.content});

  Map<String, dynamic> toJson() => {'type': type, 'content': content};

  factory LetterBlock.fromJson(Map<String, dynamic> j) =>
      LetterBlock(type: j['type'] as String? ?? 'text', content: j['content'] as String? ?? '');
}

class Letter {
  final String id;
  final int createdAt;
  final String moodIcon;
  final String moodText;
  final String tpl;
  final List<LetterBlock> blocks;

  /// 'letter' 普通信 / 'card' 灵感卡片 / 'mood_piece' 奇怪的感觉碎片
  final String kind;

  /// 是否允许被「随缘拆信」随机抽中（默认 true；false 为封存不参与随机）
  final bool allowRandom;

  /// 是否在主邮箱列表中隐藏（藏起来）
  final bool isHidden;

  /// 扩展数据：卡片标题、引子、卡片色值、感觉标签等
  final Map<String, dynamic> extra;

  const Letter({
    required this.id,
    required this.createdAt,
    required this.moodIcon,
    required this.moodText,
    required this.tpl,
    required this.blocks,
    this.kind = 'letter',
    this.allowRandom = true,
    this.isHidden = false,
    this.extra = const {},
  });

  Letter copyWith({
    bool? allowRandom,
    bool? isHidden,
    Map<String, dynamic>? extra,
  }) =>
      Letter(
        id: id,
        createdAt: createdAt,
        moodIcon: moodIcon,
        moodText: moodText,
        tpl: tpl,
        blocks: blocks,
        kind: kind,
        allowRandom: allowRandom ?? this.allowRandom,
        isHidden: isHidden ?? this.isHidden,
        extra: extra ?? this.extra,
      );

  Letter withExtraPatch(Map<String, dynamic> patch) {
    final next = Map<String, dynamic>.from(extra);
    for (final entry in patch.entries) {
      if (entry.value == null) {
        next.remove(entry.key);
      } else {
        next[entry.key] = entry.value;
      }
    }
    return copyWith(extra: next);
  }

  bool get isStarred => (extra['is_starred'] as bool?) ?? false;

  int? get unlockAt => (extra['unlock_at'] as num?)?.toInt();

  bool get isTimeLocked =>
      unlockAt != null && unlockAt! > DateTime.now().millisecondsSinceEpoch;

  int get daysUntilUnlock {
    if (unlockAt == null) return 0;
    final diffMs = unlockAt! - DateTime.now().millisecondsSinceEpoch;
    if (diffMs <= 0) return 0;
    return (diffMs / 86400000).ceil();
  }

  List<LetterReply> get replies {
    final raw = extra['replies'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((m) => LetterReply.fromJson(Map<String, dynamic>.from(m)))
        .toList();
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'created_at': createdAt,
        'mood_icon': moodIcon,
        'mood_text': moodText,
        'tpl': tpl,
        'blocks_json': jsonEncode(blocks.map((b) => b.toJson()).toList()),
        'kind': kind,
        'allow_random': allowRandom ? 1 : 0,
        'is_hidden': isHidden ? 1 : 0,
        'extra_json': jsonEncode(extra),
      };

  factory Letter.fromMap(Map<String, dynamic> m) {
    final raw = (m['blocks_json'] as String?) ?? '[]';
    final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    Map<String, dynamic> extraMap = {};
    try {
      final er = (m['extra_json'] as String?) ?? '{}';
      final decoded = jsonDecode(er);
      if (decoded is Map) extraMap = Map<String, dynamic>.from(decoded);
    } catch (_) {}
    return Letter(
      id: m['id'] as String,
      createdAt: (m['created_at'] as num).toInt(),
      moodIcon: (m['mood_icon'] as String?) ?? '☀️',
      moodText: (m['mood_text'] as String?) ?? '晴',
      tpl: (m['tpl'] as String?) ?? 'plain',
      blocks: list.map(LetterBlock.fromJson).toList(),
      kind: (m['kind'] as String?) ?? 'letter',
      allowRandom: ((m['allow_random'] as int?) ?? 1) == 1,
      isHidden: ((m['is_hidden'] as int?) ?? 0) == 1,
      extra: extraMap,
    );
  }

  Map<String, dynamic> toBackupJson() => {
        'id': id,
        'created_at': createdAt,
        'mood_icon': moodIcon,
        'mood_text': moodText,
        'tpl': tpl,
        'blocks': blocks.map((b) => b.toJson()).toList(),
        'kind': kind,
        'allow_random': allowRandom,
        'is_hidden': isHidden,
        'extra': extra,
      };

  factory Letter.fromBackupJson(Map<String, dynamic> j) {
    final list = ((j['blocks'] as List?) ?? []).cast<Map<String, dynamic>>();
    return Letter(
      id: j['id'] as String,
      createdAt: (j['created_at'] as num).toInt(),
      moodIcon: (j['mood_icon'] as String?) ?? '☀️',
      moodText: (j['mood_text'] as String?) ?? '晴',
      tpl: (j['tpl'] as String?) ?? 'plain',
      blocks: list.map(LetterBlock.fromJson).toList(),
      kind: (j['kind'] as String?) ?? 'letter',
      allowRandom: (j['allow_random'] as bool?) ?? true,
      isHidden: (j['is_hidden'] as bool?) ?? false,
      extra: j['extra'] is Map ? Map<String, dynamic>.from(j['extra'] as Map) : {},
    );
  }

  /// 参与「随缘拆信」池子时必须满足的条件（未隐藏、允许随机、且未处于定时封存期）
  bool get isEligibleForDraw => allowRandom && !isHidden && !isTimeLocked;

  String get brief {
    if (kind == 'card') {
      final prompt = displayCardPrompt(extra);
      final base = displayCardTitle(extra) + ': ' + prompt;
      final userTexts = blocks.where((b) => b.type == 'text' && b.content.trim().isNotEmpty).map((b) => b.content.trim()).toList();
      final userPart = userTexts.isNotEmpty ? userTexts.join(' ') : '';
      final joined = userPart.isEmpty ? base : base + ' — ' + userPart;
      return joined.length > 60 ? joined.substring(0, 60) + '…' : joined;
    }
    if (kind == 'mood_piece') {
      final tags = (extra['tags'] as List?)?.cast<String>() ?? const [];
      final tagStr = tags.isNotEmpty ? tags.join(' · ') : '一种说不出的感觉';
      return tagStr.length > 60 ? '${tagStr.substring(0, 60)}…' : tagStr;
    }
    final parts = <String>[];
    for (final b in blocks) {
      if (b.type == 'text' && b.content.trim().isNotEmpty) {
        parts.add(b.content.trim());
      } else if (b.type == 'image') {
        parts.add(tr("［插图］"));
      }
    }
    final joined = parts.join(' ').replaceAll(RegExp(r'\s+'), ' ');
    return joined.length > 60 ? '${joined.substring(0, 60)}…' : joined;
  }

  String get titleText {
    if (kind == 'card') return displayCardTitle(extra);
    if (kind == 'mood_piece') {
      final tags = (extra['tags'] as List?)?.cast<String>() ?? const [];
      if (tags.isNotEmpty) {
        final t = localizedStoredTags(tags).take(2).join(' · ');
        return tags.length > 2 ? '$t …' : t;
      }
      return tr("奇怪的感觉");
    }
    for (final b in blocks) {
      if (b.type == 'text' && b.content.trim().isNotEmpty) {
        final clean = b.content.trim().replaceAll(RegExp(r'\s+'), ' ');
        return clean.length > 14 ? '${clean.substring(0, 14)}…' : clean;
      }
    }
    final hasImg = blocks.any((b) => b.type == 'image');
    return hasImg ? tr("一张随手拍下的瞬间") : tr("一封无字小信");
  }

  Set<String> get imageNames =>
      blocks.where((b) => b.type == 'image').map((b) => b.content).toSet();
}
