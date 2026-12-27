import 'package:letters_app/l10n/strings.dart';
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
  if (Lang.isEn) return '${kMonthsEnShort[d.month - 1]} ${d.day}, ${d.year}';
  return '${d.year}年${d.month}月${d.day}日';
}

String fmtTime(int ts) {
  final d = DateTime.fromMillisecondsSinceEpoch(ts);
  return '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}

int diffDays(int ts) {
  final days = DateTime.now().difference(DateTime.fromMillisecondsSinceEpoch(ts)).inDays;
  return days < 0 ? 0 : days;
}

String tplLabel(String id) {
  if (!Lang.isEn) return tplById(id).name;
  switch (id) {
    case 'plain': return 'Ivory Letter';
    case 'cream': return 'Warm Cream';
    case 'pink': return 'Blush Pink';
    case 'snowCard': return 'First Snow Card';
    case 'cloudCard': return 'Cloud Meadow Card';
    case 'roseCard': return 'Sunlit Rose Card';
    case 'veilCloud': return 'Cloud Veil';
    case 'veilSnow': return 'Snow Veil';
    default: return tplById(id).name;
  }
}

String moodLabel(String icon, String zhText) {
  if (!Lang.isEn) return zhText;
  switch (icon) {
    case '☀️': return 'Sunny';
    case '🌧️': return 'Rainy';
    case '🌙': return 'Night';
    case '🍃': return 'Breezy';
    case '☕': return 'Warm';
    case '✨': return 'Sparkle';
    case '🥹': return 'Moved';
    case '🌷': return 'Little Joy';
    default: return zhText;
  }
}

String eraPhrase(int ts) {
  final d = DateTime.fromMillisecondsSinceEpoch(ts);
  final m = d.month;
  final h = d.hour;
  if (Lang.isEn) {
    final season = (m == 12 || m <= 2) ? 'winter' : (m <= 5 ? 'spring' : (m <= 8 ? 'summer' : 'autumn'));
    String tod = 'night';
    if (h >= 5 && h < 10) tod = 'morning';
    else if (h >= 10 && h < 14) tod = 'afternoon';
    else if (h >= 14 && h < 18) tod = 'dusk';
    else if (h >= 23 || h < 5) tod = 'late night';
    final days = diffDays(ts);
    return 'Written $days ${days == 1 ? 'day' : 'days'} ago · a $season $tod';
  }
  final season = (m == 12 || m <= 2) ? '冬天' : (m <= 5 ? '春天' : (m <= 8 ? '夏天' : '秋天'));
  String tod = '夜晚';
  if (h >= 5 && h < 10) tod = '清晨';
  else if (h >= 10 && h < 14) tod = '午后';
  else if (h >= 14 && h < 18) tod = '黄昏';
  else if (h >= 23 || h < 5) tod = '深夜';
  return '写于 ${diffDays(ts)} 天前 · 那个$season$tod';
}

const String kFontFamily = 'LXGW';
