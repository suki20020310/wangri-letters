import 'package:letters_app/l10n/strings.dart';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;

import '../data/letter_db.dart';
import '../models/letter.dart';
import '../ui/letter_widgets.dart';
import '../ui/mailbox_painter.dart';
import '../ui/theme.dart';
import 'draw_and_read.dart';

class BoxPage extends StatefulWidget {
  final int version;
  final VoidCallback onChanged;

  const BoxPage({super.key, required this.version, required this.onChanged});

  @override
  State<BoxPage> createState() => _BoxPageState();
}

class _BoxPageState extends State<BoxPage> {
  List<Letter> _letters = [];
  Map<String, dynamic> _settings = {
    'mailbox_skin': 'red_postbox',
    'show_brief_on_envelope': false,
    'show_hidden': false,
    'draw_min_days': 7,
  };
  bool _loading = true;
  bool _busyBackup = false;
  String _filterKind = 'all'; // all / starred / letter / card / mood_piece / locked / has_image
  bool _showSearch = false;
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void didUpdateWidget(covariant BoxPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.version != widget.version) _reload();
  }

  Future<void> _reload() async {
    final list = await LetterDb.getAllLetters();
    final settings = await LetterDb.loadSettings();
    if (!mounted) return;
    setState(() {
      _letters = list;
      _settings = settings;
      _loading = false;
    });
  }

  Future<void> _updateSetting(String key, dynamic value) async {
    setState(() => _settings[key] = value);
    await LetterDb.saveSettings(_settings);
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontSize: 13)),
        backgroundColor: const Color(0xE632261C),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  String get _skinId => (_settings['mailbox_skin'] as String?) ?? 'red_postbox';
  bool get _showBrief => (_settings['show_brief_on_envelope'] as bool?) ?? false;
  bool get _showHidden => (_settings['show_hidden'] as bool?) ?? false;
  int get _drawMinDays => (_settings['draw_min_days'] as num?)?.toInt() ?? 7;

  bool _matchesQuery(Letter l, String q) {
    if (q.isEmpty) return true;
    final lower = q.toLowerCase();
    if (l.titleText.toLowerCase().contains(lower)) return true;
    if (l.brief.toLowerCase().contains(lower)) return true;
    if (l.moodText.toLowerCase().contains(lower) || moodLabel(l.moodIcon, l.moodText).toLowerCase().contains(lower)) return true;
    for (final b in l.blocks) {
      if (b.type == 'text' && b.content.toLowerCase().contains(lower)) return true;
    }
    for (final r in l.replies) {
      if (r.content.toLowerCase().contains(lower)) return true;
    }
    return false;
  }

  bool _matchesFilter(Letter l) {
    switch (_filterKind) {
      case 'starred':
        return l.isStarred;
      case 'letter':
        return l.kind == 'letter';
      case 'card':
        return l.kind == 'card';
      case 'mood_piece':
        return l.kind == 'mood_piece';
      case 'locked':
        return l.isTimeLocked;
      case 'has_image':
        return l.imageNames.isNotEmpty;
      case 'all':
      default:
        return true;
    }
  }

  void _openSkinPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.bg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr("挑一个喜欢的邮箱"), style: TextStyle(fontFamily: kFontFamily, fontSize: 23, color: AppColors.ink)),
                const SizedBox(height: 4),
                Text(tr("以后寄出的信，都会飞进你挑的这只邮筒里"), style: TextStyle(fontSize: 12.5, color: AppColors.muted)),
                const SizedBox(height: 14),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.82,
                  children: kMailboxSkins.map((skin) {
                    final selected = skin.id == _skinId;
                    return GestureDetector(
                      onTap: () {
                        Navigator.pop(ctx);
                        _updateSetting('mailbox_skin', skin.id);
                        _toast(trp("已换上「{0}」📮", [skin.displayName]));
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.paper,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: selected ? AppColors.accent : AppColors.line, width: selected ? 2 : 1),
                        ),
                        child: Column(
                          children: [
                            const SizedBox(height: 4),
                            MailboxArt(skinId: skin.id, width: 130, height: 105),
                            const SizedBox(height: 6),
                            Text(skin.displayName, style: TextStyle(fontFamily: kFontFamily, fontSize: 15, fontWeight: selected ? FontWeight.w600 : FontWeight.normal, color: selected ? AppColors.accent : AppColors.ink)),
                            const SizedBox(height: 3),
                            Text(skin.displayDesc, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10.5, color: AppColors.muted, height: 1.35)),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _langChip(StateSetter setSheetState, String pref, String label) {
    final active = Lang.appLangPref == pref;
    return Expanded(
      child: OutlinedButton(
        onPressed: () async {
          Lang.applyPref(pref);
          setSheetState(() {});
          await _updateSetting('app_lang', pref);
          setSheetState(() {});
        },
        style: OutlinedButton.styleFrom(
          backgroundColor: active ? const Color(0xFFFBE9E4) : const Color(0xFFFFFDF8),
          side: BorderSide(color: active ? AppColors.accent : AppColors.line),
          foregroundColor: active ? AppColors.accent : const Color(0xFF6B5B4C),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: Text(label, style: const TextStyle(fontSize: 12)),
      ),
    );
  }

  void _openSettingsSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.paper,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final brief = _settings['show_brief_on_envelope'] as bool? ?? false;
            final hidden = _settings['show_hidden'] as bool? ?? false;
            final minDays = (_settings['draw_min_days'] as num?)?.toInt() ?? 7;
            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tr("邮箱显隐与备份"), style: TextStyle(fontFamily: kFontFamily, fontSize: 22, color: AppColors.ink)),
                    const SizedBox(height: 12),
                                        Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(tr("语言"), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    ),
                    Row(
                      children: [
                        _langChip(setSheetState, 'system', Lang.isEn ? 'System' : '跟随系统'),
                        const SizedBox(width: 8),
                        _langChip(setSheetState, 'zh', '中文'),
                        const SizedBox(width: 8),
                        _langChip(setSheetState, 'en', 'English'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Divider(height: 20, color: AppColors.line),
SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: AppColors.accent,
                      title: Text(tr("信封外显示内容摘要"), style: TextStyle(fontSize: 15)),
                      subtitle: Text(tr("关掉就是封口真信封：只露邮票、邮戳和日期，看不到写了啥"), style: TextStyle(fontSize: 12)),
                      value: brief,
                      onChanged: (v) {
                        setSheetState(() {});
                        _updateSetting('show_brief_on_envelope', v);
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: AppColors.accent,
                      title: Text(tr("显示被藏起来的信"), style: TextStyle(fontSize: 15)),
                      subtitle: Text(tr("点开单封信菜单里的「藏起来」后，平时不会出现在邮箱里"), style: TextStyle(fontSize: 12)),
                      value: hidden,
                      onChanged: (v) {
                        setSheetState(() {});
                        _updateSetting('show_hidden', v);
                      },
                    ),
                    const Divider(height: 24, color: AppColors.line),
                    Text(tr("随缘拆信 · 发酵天数阈值"), style: TextStyle(fontSize: 15, color: AppColors.ink)),
                    const SizedBox(height: 4),
                    Text(tr("优先从写满设定天数的信里随机抽，让心事沉淀一下再重逢"), style: TextStyle(fontSize: 12, color: AppColors.muted)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: [0, 3, 7, 30].map((d) {
                        final active = minDays == d;
                        return ChoiceChip(
                          label: Text(d == 0 ? tr("不限天数") : trp("满 {0} 天", [d]), style: TextStyle(fontSize: 12.5, color: active ? Colors.white : AppColors.ink)),
                          selected: active,
                          selectedColor: AppColors.accent,
                          backgroundColor: const Color(0xFFF3EBDD),
                          onSelected: (_) async {
                            HapticFeedback.selectionClick();
                            await _updateSetting('draw_min_days', d);
                            widget.onChanged();
                            setSheetState(() {});
                          },
                        );
                      }).toList(),
                    ),
                    const Divider(height: 26, color: AppColors.line),
                    Text(tr("数据备份（建议定期存一份到网盘或电脑）"), style: TextStyle(fontSize: 13, color: AppColors.muted)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _busyBackup ? null : () {
                              Navigator.pop(ctx);
                              _exportBackup();
                            },
                            icon: const Icon(Icons.upload_outlined, size: 18),
                            label: Text(tr("导出备份包")),
                            style: OutlinedButton.styleFrom(foregroundColor: AppColors.accent, side: const BorderSide(color: AppColors.accent), padding: const EdgeInsets.symmetric(vertical: 11)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _busyBackup ? null : () {
                              Navigator.pop(ctx);
                              _restoreBackup();
                            },
                            icon: const Icon(Icons.download_outlined, size: 18),
                            label: Text(tr("从备份恢复")),
                            style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFF6B5B4C), side: const BorderSide(color: AppColors.line), padding: const EdgeInsets.symmetric(vertical: 11)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _openLetterMenu(Letter letter) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.paper,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        Letter current = letter;
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(current.titleText, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: kFontFamily, fontSize: 20, color: AppColors.ink)),
                    const SizedBox(height: 4),
                    Text(trp("写于 {0} · 写于 {1} 天前", [fmtDate(letter.createdAt), diffDays(letter.createdAt)]), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: AppColors.accent,
                      title: Text(tr("星标收藏这封信"), style: TextStyle(fontSize: 15)),
                      subtitle: Text(tr("方便以后在邮箱里一键筛选出最珍贵的几封"), style: TextStyle(fontSize: 12)),
                      value: current.isStarred,
                      onChanged: (v) async {
                        final updated = current.withExtraPatch({'is_starred': v});
                        current = updated;
                        await LetterDb.updateLetterExtra(updated);
                        setSheetState(() {});
                        _reload();
                        widget.onChanged();
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: AppColors.accent,
                      title: Text(tr("允许在「随缘拆信」中被抽中"), style: TextStyle(fontSize: 15)),
                      subtitle: Text(tr("关掉后这封信只安静收在邮箱，随机拆绝不会抽到它"), style: TextStyle(fontSize: 12)),
                      value: current.allowRandom,
                      onChanged: (v) async {
                        final updated = current.copyWith(allowRandom: v);
                        current = updated;
                        await LetterDb.updateLetterVisibility(updated);
                        setSheetState(() {});
                        _reload();
                        widget.onChanged();
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: AppColors.accent,
                      title: Text(tr("把这封信藏起来"), style: TextStyle(fontSize: 15)),
                      subtitle: Text(tr("平时不在邮箱信封堆里显示（也不会被随机拆到）"), style: TextStyle(fontSize: 12)),
                      value: current.isHidden,
                      onChanged: (v) async {
                        final updated = current.copyWith(isHidden: v);
                        current = updated;
                        await LetterDb.updateLetterVisibility(updated);
                        setSheetState(() {});
                        if (ctx.mounted) Navigator.pop(ctx);
                        _reload();
                        widget.onChanged();
                        if (v) _toast(tr("已把这封信收进暗格（右上角 ⚙️ 可重新显示）"));
                      },
                    ),
                    const Divider(height: 20, color: AppColors.line),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _confirmDelete(letter);
                      },
                      icon: const Icon(Icons.delete_outline, color: AppColors.accent, size: 20),
                      label: Text(tr("删除这封信"), style: TextStyle(color: AppColors.accent)),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _confirmDelete(Letter letter) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.paper,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(tr("删掉这封信？"), style: TextStyle(fontFamily: kFontFamily, color: AppColors.ink)),
        content: Text(tr("删掉后就不能再打开了。舍不得的话建议先导出备份。"), style: TextStyle(fontSize: 14, height: 1.6, color: Color(0xFF6F6051))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr("留着"), style: TextStyle(color: AppColors.muted))),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent, foregroundColor: Colors.white), child: Text(tr("确认删除"))),
        ],
      ),
    );
    if (ok == true) {
      await LetterDb.deleteLetter(letter.id);
      _reload();
      widget.onChanged();
    }
  }

  Future<void> _exportBackup() async {
    setState(() => _busyBackup = true);
    try {
      await LetterDb.exportAndShareBackup();
      _toast(tr("备份包已生成，可在分享面板发送到微信或网盘 📦"));
    } catch (e) {
      _toast(trp("导出失败：{0}", [e]));
    } finally {
      if (mounted) setState(() => _busyBackup = false);
    }
  }

  Future<void> _restoreBackup() async {
    setState(() => _busyBackup = true);
    try {
      final res = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: ['zip']);
      if (res.isNotEmpty) {
        final bytes = await res.first.xFile.readAsBytes();
        final added = await LetterDb.importFromZipBytes(bytes);
        await _reload();
        widget.onChanged();
        _toast(trp("恢复完成：新增 {0} 封信（原有信件未动）", [added]));
      }
    } catch (e) {
      _toast('恢复失败：${e.toString().replaceAll('FormatException: ', '')}');
    } finally {
      if (mounted) setState(() => _busyBackup = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator(color: AppColors.accent));

    final skin = skinById(_skinId);
    final baseVisible = _letters.where((l) => _showHidden || !l.isHidden).toList();
    final visibleLetters = baseVisible.where((l) => _matchesFilter(l) && _matchesQuery(l, _query)).toList();
    final hiddenCount = _letters.where((l) => l.isHidden).length;
    final drawEligibleCount = _letters.where((l) => l.isEligibleForDraw).length;
    final lockedCount = _letters.where((l) => l.isTimeLocked).length;

    return RefreshIndicator(
      color: AppColors.accent,
      backgroundColor: AppColors.paper,
      onRefresh: _reload,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 105),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tr("我的邮箱"), style: TextStyle(fontFamily: kFontFamily, fontSize: 28, fontWeight: FontWeight.w600, letterSpacing: 2)),
                  const SizedBox(height: 4),
                  Text(trp("{0} · 共收着 {1} 封信", [skin.displayName, _letters.length]), style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
                ],
              ),
              Row(
                children: [
                  OutlinedButton(
                    onPressed: _openSkinPicker,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.line),
                      backgroundColor: const Color(0xFFFFFDF8),
                      foregroundColor: const Color(0xFF7B6855),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    ),
                    child: Text(tr("换邮箱 🎨"), style: TextStyle(fontSize: 12)),
                  ),
                  const SizedBox(width: 6),
                  OutlinedButton(
                    onPressed: _openSettingsSheet,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.line),
                      backgroundColor: const Color(0xFFFFFDF8),
                      foregroundColor: const Color(0xFF7B6855),
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    ),
                    child: const Text('⚙️', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          // 邮筒主视觉卡
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFFAF4E8), Color(0xFFF1E7D5)]),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFE2D5C0)),
            ),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              children: [
                MailboxArt(skinId: _skinId, width: 205, height: 172),
                const SizedBox(height: 4),
                Text('「${skin.displayName}」', style: const TextStyle(fontFamily: kFontFamily, fontSize: 19, color: AppColors.ink)),
                const SizedBox(height: 4),
                Text(skin.displayDesc, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: [
                    _statChip('可随缘拆 $drawEligibleCount 封${_drawMinDays > 0 ? ' (≥$_drawMinDays天)' : ''}', const Color(0xFFF3E6D2)),
                    if (lockedCount > 0) _statChip(trp("定时封存 {0} 封", [lockedCount]), const Color(0xFFF6E3DC)),
                    if (hiddenCount > 0) _statChip(trp("藏起 {0} 封", [hiddenCount]), const Color(0xFFECE6DC)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // 快捷「看到/看不到」切换
          Center(
            child: GestureDetector(
              onTap: () => _updateSetting('show_brief_on_envelope', !_showBrief),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: _showBrief ? const Color(0xFFFBE9E4) : const Color(0xFFFFFDF8),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: _showBrief ? AppColors.accent : AppColors.line),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_showBrief ? Icons.visibility_outlined : Icons.mark_email_unread_outlined, size: 16, color: _showBrief ? AppColors.accent : const Color(0xFF7B6855)),
                    const SizedBox(width: 6),
                    Text(_showBrief ? tr("当前：信封外可见摘要（点我换成封口模式）") : tr("当前：封口真信封（点我可看摘要）"), style: TextStyle(fontSize: 12, color: _showBrief ? AppColors.accent : const Color(0xFF7B6855))),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          // 信槽托盘：一封一封插放在那里
          Container(
            decoration: BoxDecoration(
              color: skin.trayColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0x33A58C6E)),
            ),
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 6, right: 4, bottom: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(tr("邮箱里的信封"), style: TextStyle(fontFamily: kFontFamily, fontSize: 16, color: Color(0xFF6F5B48))),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _showSearch = !_showSearch;
                                if (!_showSearch) {
                                  _searchCtrl.clear();
                                  _query = '';
                                }
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                              decoration: BoxDecoration(
                                color: _showSearch ? const Color(0xFFFBE9E4) : const Color(0x99FFFDF8),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: _showSearch ? AppColors.accent : AppColors.line),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.search, size: 14, color: _showSearch ? AppColors.accent : AppColors.muted),
                                  const SizedBox(width: 3),
                                  Text(_showSearch ? tr("收起") : tr("搜索"), style: TextStyle(fontSize: 11, color: _showSearch ? AppColors.accent : AppColors.muted)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (_showSearch) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (v) => setState(() => _query = v.trim()),
                      style: const TextStyle(fontSize: 13.5, color: AppColors.ink),
                      decoration: InputDecoration(
                        isDense: true,
                        filled: true,
                        fillColor: const Color(0xFFFFFDF8),
                        prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.muted),
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close, size: 16, color: AppColors.muted),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  setState(() => _query = '');
                                },
                              )
                            : null,
                        hintText: tr("搜索信件文字、心情、标签或回信…"),
                        hintStyle: const TextStyle(fontSize: 12.5, color: Color(0xFFB7A794)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.line)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.line)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.accent)),
                      ),
                    ),
                  ),
                ],
                SizedBox(
                  height: 34,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _filterChip('all', tr("全部")),
                      _filterChip('starred', tr("⭐ 收藏")),
                      _filterChip('letter', tr("✍️ 信件")),
                      _filterChip('card', tr("🎴 灵感卡")),
                      _filterChip('mood_piece', tr("🫧 感觉")),
                      if (lockedCount > 0) _filterChip('locked', tr("⏳ 定时信")),
                      _filterChip('has_image', tr("🖼️ 有图")),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                if (visibleLetters.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 30),
                    child: Text(
                      (_query.isNotEmpty || _filterKind != 'all')
                          ? tr("没有符合当前筛选条件的信\n换个关键词或点「全部」看看吧")
                          : (hiddenCount > 0 ? tr("信封都收进暗格里啦\n右上角 ⚙️ 打开「显示被藏起来的信」就能看到") : tr("邮箱还空着\n去「写信」页写一句、抽张卡或者随手拍张照吧")),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontFamily: kFontFamily, fontSize: 15, color: AppColors.muted, height: 1.8),
                    ),
                  )
                else
                  ...List.generate(visibleLetters.length, (i) => _buildEnvelopeSlot(visibleLetters[i], i)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String id, String label) {
    final active = _filterKind == id;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _filterKind = id);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? AppColors.accent : const Color(0xCCFFFDF8),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: active ? AppColors.accent : AppColors.line),
          ),
          child: Text(label, style: TextStyle(fontSize: 11.5, color: active ? Colors.white : const Color(0xFF6F5B48))),
        ),
      ),
    );
  }

  Future<void> _openEnvelope(Letter letter) async {
    if (letter.isTimeLocked) {
      final unlockEarly = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppColors.paper,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Text(tr("这封信还在时间胶囊里 ⏳"), style: TextStyle(fontFamily: kFontFamily, color: AppColors.ink)),
          content: Text(
            trp("约定在 {0} 启封（还差 {1} 天）。\n要留给那天的自己，还是现在就提前拆开？", [fmtDate(letter.unlockAt!), letter.daysUntilUnlock]),
            style: const TextStyle(fontSize: 14, height: 1.65, color: Color(0xFF6F6051)),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr("提前拆封"), style: TextStyle(color: AppColors.muted))),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, false),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent, foregroundColor: Colors.white),
              child: Text(tr("留给那天")),
            ),
          ],
        ),
      );
      if (unlockEarly != true || !mounted) return;
      final unlocked = letter.withExtraPatch({'unlock_at': null});
      await LetterDb.updateLetterExtra(unlocked);
      await _reload();
      widget.onChanged();
      if (!mounted) return;
      letter = unlocked;
    }

    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => ReadLetterPage(letter: letter, fromDraw: false)),
    );
    if (changed == true) {
      _reload();
      widget.onChanged();
    }
  }

  Widget _statChip(String text, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Text(text, style: const TextStyle(fontSize: 11.5, color: Color(0xFF7A6147))),
    );
  }

  Widget _buildEnvelopeSlot(Letter letter, int index) {
    final d = DateTime.fromMillisecondsSinceEpoch(letter.createdAt);
    final imgNames = letter.imageNames.toList();
    final angle = (index.isEven ? -0.008 : 0.008); // 微微手塞信封的自然斜度

    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Transform.rotate(
        angle: angle,
        child: GestureDetector(
          onTap: () => _openEnvelope(letter),
          child: Hero(
            tag: 'env_${letter.id}',
            child: Material(
              color: Colors.transparent,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFFCF8EF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE5DAC7)),
                  boxShadow: const [BoxShadow(color: Color(0x1A624A2D), blurRadius: 12, offset: Offset(0, 5))],
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    Positioned(
                      top: 0, left: 0, right: 0,
                      child: SizedBox(
                        height: 28,
                        child: ClipPath(clipper: TriangleClipper(), child: const ColoredBox(color: Color(0xFFF1E8D8))),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 8, 10, 13),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: 52,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Transform.rotate(
                                  angle: -0.08,
                                  child: Container(
                                    width: 34, height: 42,
                                    decoration: BoxDecoration(color: Colors.white, border: Border.all(color: const Color(0xFFD6C8B4))),
                                    padding: const EdgeInsets.all(2.5),
                                    child: imgNames.isNotEmpty
                                        ? Image.file(File(LetterDb.imageFilePath(imgNames.first)), fit: BoxFit.cover)
                                        : Center(child: Text(letter.kind == 'card' ? '🎴' : (letter.kind == 'mood_piece' ? '🫧' : '🌿'), style: const TextStyle(fontSize: 17))),
                                  ),
                                ),
                                const Spacer(),
                                if (letter.isStarred)
                                  const Padding(
                                    padding: EdgeInsets.only(top: 5, right: 4),
                                    child: Icon(Icons.star_rounded, size: 17, color: Color(0xFFD49A3A)),
                                  ),
                                if (letter.isTimeLocked)
                                  const Padding(
                                    padding: EdgeInsets.only(top: 6, right: 4),
                                    child: Icon(Icons.hourglass_bottom_rounded, size: 15, color: AppColors.accent),
                                  ),
                                if (!letter.allowRandom)
                                  const Padding(
                                    padding: EdgeInsets.only(top: 6, right: 4),
                                    child: Icon(Icons.lock_outline, size: 15, color: Color(0xFF9A7B60)),
                                  ),
                                SmallPostmark(date: d),
                                SizedBox(
                                  width: 30, height: 40,
                                  child: IconButton(
                                    tooltip: tr("信封设置"),
                                    padding: EdgeInsets.zero,
                                    onPressed: () => _openLetterMenu(letter),
                                    icon: const Icon(Icons.more_vert, size: 19, color: AppColors.muted),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          if (letter.isTimeLocked) ...[
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    trp("⏳ 定时信 · 封存至 {0}", [fmtDate(letter.unlockAt!)]),
                                    style: const TextStyle(fontFamily: kFontFamily, fontSize: 16, color: AppColors.accent, fontWeight: FontWeight.w600),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(color: const Color(0xFFFBE9E4), borderRadius: BorderRadius.circular(10)),
                                  child: Text(trp("还差 {0} 天", [letter.daysUntilUnlock]), style: const TextStyle(fontSize: 11, color: AppColors.accent)),
                                ),
                              ],
                            ),
                          ] else if (_showBrief) ...[
                            Text('${letter.moodIcon} ${letter.titleText}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: kFontFamily, fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.ink)),
                            const SizedBox(height: 4),
                            Text(letter.brief, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: kFontFamily, fontSize: 14, color: Color(0xFF6F6051), height: 1.5)),
                          ] else ...[
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '一封封好的信 · ${letter.kind == 'card' ? '灵感卡' : (letter.kind == 'mood_piece' ? '感觉碎片' : '来信')}',
                                    style: const TextStyle(fontFamily: kFontFamily, fontSize: 16.5, color: Color(0xFF5C4C3D)),
                                  ),
                                ),
                                // 封口小火漆印标记
                                Container(
                                  width: 24, height: 24,
                                  decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFB44335)),
                                  child: Center(child: Text(tr("往"), style: TextStyle(fontFamily: kFontFamily, fontSize: 11, color: Color(0xFFF7DFD6)))),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Text(fmtDate(letter.createdAt), style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                                  if (letter.replies.isNotEmpty) ...[
                                    const SizedBox(width: 8),
                                    Text(trp("💬 {0} 条回信", [letter.replies.length]), style: const TextStyle(fontSize: 11, color: AppColors.accent)),
                                  ],
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(color: const Color(0xFFF3EADB), borderRadius: BorderRadius.circular(9)),
                                child: Text(trp("写于 {0} 天前", [diffDays(letter.createdAt)]), style: const TextStyle(fontSize: 10.5, color: Color(0xFF8A6A4D))),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
