import 'package:flutter_test/flutter_test.dart';
import 'package:letters_app/models/letter.dart';
import 'package:letters_app/ui/theme.dart';

void main() {
  group('Letter 模型与备份序列化', () {
    test('普通信件 JSON 往返保持字段一致', () {
      const l = Letter(
        id: 'l_test_1',
        createdAt: 1700000000000,
        moodIcon: '🌙',
        moodText: '夜',
        tpl: 'plain',
        blocks: [
          LetterBlock(type: 'text', content: '今天看了一会云。'),
          LetterBlock(type: 'image', content: 'photo_1.jpg'),
        ],
      );
      final restored = Letter.fromMap(l.toMap());
      expect(restored.id, l.id);
      expect(restored.createdAt, l.createdAt);
      expect(restored.kind, 'letter');
      expect(restored.allowRandom, true);
      expect(restored.isHidden, false);
      expect(restored.blocks.length, 2);
      expect(restored.imageNames, {'photo_1.jpg'});
    });

    test('备份 JSON 兼容 v1 旧格式（缺少新字段时给默认值）', () {
      final oldBackup = {
        'id': 'old_1',
        'created_at': 1700000000000,
        'mood_icon': '☀️',
        'mood_text': '晴',
        'tpl': 'cream',
        'blocks': [
          {'type': 'text', 'content': '旧版备份的信'}
        ],
      };
      final l = Letter.fromBackupJson(oldBackup);
      expect(l.kind, 'letter');
      expect(l.allowRandom, true);
      expect(l.isHidden, false);
      expect(l.isEligibleForDraw, true);
    });

    test('设为不参与随机或被隐藏的信不会进入随机池', () {
      const base = Letter(
        id: 's', createdAt: 0, moodIcon: '☀️', moodText: '晴', tpl: 'plain',
        blocks: [LetterBlock(type: 'text', content: '秘密')],
      );
      expect(base.copyWith(allowRandom: false).isEligibleForDraw, false);
      expect(base.copyWith(isHidden: true).isEligibleForDraw, false);
      expect(base.isEligibleForDraw, true);
    });

    test('无文字的灵感卡片也能正常生成标题与摘要', () {
      const card = Letter(
        id: 'c1', createdAt: 0, moodIcon: '✨', moodText: '闪光', tpl: 'plain',
        kind: 'card', blocks: [],
        extra: {'card_title': '今日片名', 'card_prompt': '给今天起个片名吧'},
      );
      expect(card.titleText, '今日片名');
      expect(card.brief.contains('灵感卡') || card.brief.contains('今日片名'), true);
    });
  });

  group('时间戳文案 eraPhrase', () {
    test('输出包含「写于 N 天前」和季节时段', () {
      final ts = DateTime.now().subtract(const Duration(days: 12)).millisecondsSinceEpoch;
      final phrase = eraPhrase(ts);
      expect(phrase, contains('写于 12 天前'));
      expect(phrase.contains('春') || phrase.contains('夏') || phrase.contains('秋') || phrase.contains('冬'), true);
    });
  });
}
