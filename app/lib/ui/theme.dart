import 'package:flutter/material.dart';

class AppColors {
  static const bg = Color(0xFFF7F2E8);
  static const paper = Color(0xFFFBF7EF);
  static const ink = Color(0xFF3A2F26);
  static const muted = Color(0xFF93816F);
  static const line = Color(0xFFE6DCCB);
  static const accent = Color(0xFFB85C4A);
  static const wax1 = Color(0xFFC4513F);
  static const wax2 = Color(0xFF8F2D22);
  static const cream = Color(0xFFF9F0DC);
  static const pink = Color(0xFFFBEEEA);
}

class LetterTemplate {
  final String id;
  final String name;
  final Color paperColor;
  final String? headAsset;
  final String? bgAsset;

  const LetterTemplate({
    required this.id,
    required this.name,
    this.paperColor = AppColors.paper,
    this.headAsset,
    this.bgAsset,
  });
}

const List<LetterTemplate> kTemplates = [
  LetterTemplate(id: 'plain', name: '米白信笺'),
  LetterTemplate(id: 'cream', name: '奶油暖纸', paperColor: AppColors.cream),
  LetterTemplate(id: 'pink', name: '淡粉信笺', paperColor: AppColors.pink),
  LetterTemplate(
    id: 'snowCard',
    name: '初雪明信片',
    headAsset: 'assets/images/paper_snow.jpg',
  ),
  LetterTemplate(
    id: 'cloudCard',
    name: '云端明信片',
    headAsset: 'assets/images/paper_cloud.jpg',
  ),
  LetterTemplate(
    id: 'roseCard',
    name: '暖窗明信片',
    headAsset: 'assets/images/paper_window.jpg',
  ),
  LetterTemplate(
    id: 'veilCloud',
    name: '蒲公英底纹',
    bgAsset: 'assets/images/paper_cloud.jpg',
  ),
  LetterTemplate(
    id: 'veilSnow',
    name: '初雪底纹',
    bgAsset: 'assets/images/paper_snow.jpg',
  ),
];

LetterTemplate tplById(String id) {
  return kTemplates.firstWhere((t) => t.id == id, orElse: () => kTemplates.first);
}

class MoodItem {
  final String icon;
  final String text;
  const MoodItem(this.icon, this.text);
}

const List<MoodItem> kMoods = [
  MoodItem('☀️', '晴'),
  MoodItem('🌧️', '雨'),
  MoodItem('🌙', '夜'),
  MoodItem('🍃', '风'),
  MoodItem('☕', '暖'),
  MoodItem('✨', '闪光'),
  MoodItem('🥹', '感动'),
  MoodItem('🌷', '小确幸'),
];

const List<String> kEmojis = [
  '😊', '🥹', '😂', '🤔', '🥰', '😴',
  '🌷', '🍂', '☕', '🌙', '✨', '🎐',
  '🧸', '🍓', '🎧', '📮', '🫂', '❤️',
  '🍊', '🎆', '📖', '🕊️', '🌿', '🌈',
];

const List<String> kPresetStickers = [
  'paper_cloud.jpg',
  'paper_snow.jpg',
  'paper_window.jpg',
];

String fmtDate(int ts) {
  final d = DateTime.fromMillisecondsSinceEpoch(ts);
  return '${d.year}年${d.month}月${d.day}日';
}

String fmtTime(int ts) {
  final d = DateTime.fromMillisecondsSinceEpoch(ts);
  final h = d.hour.toString().padLeft(2, '0');
  final m = d.minute.toString().padLeft(2, '0');
  return '$h:$m';
}

int diffDays(int ts) {
  final diff = DateTime.now().difference(DateTime.fromMillisecondsSinceEpoch(ts));
  final days = diff.inDays;
  return days < 0 ? 0 : days;
}

String eraPhrase(int ts) {
  final d = DateTime.fromMillisecondsSinceEpoch(ts);
  final m = d.month;
  final h = d.hour;
  final String season;
  if (m == 12 || m <= 2) {
    season = '冬天';
  } else if (m <= 5) {
    season = '春天';
  } else if (m <= 8) {
    season = '夏天';
  } else {
    season = '秋天';
  }
  String tod = '夜晚';
  if (h >= 5 && h < 10) {
    tod = '清晨';
  } else if (h >= 10 && h < 14) {
    tod = '午后';
  } else if (h >= 14 && h < 18) {
    tod = '黄昏';
  } else if (h >= 23 || h < 5) {
    tod = '深夜';
  }
  return '写于 ${diffDays(ts)} 天前 · 那个$season$tod';
}

const String kFontFamily = 'LXGW';
