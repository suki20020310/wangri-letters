import 'package:letters_app/l10n/strings.dart';
import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback, PlatformException;
import 'package:image_picker/image_picker.dart';

import '../data/cards_pool.dart';
import '../data/letter_db.dart';
import '../models/letter.dart';
import '../ui/letter_widgets.dart';
import '../ui/send_animation.dart';
import '../ui/theme.dart';

class EditBlock {
  final String type;
  TextEditingController? ctrl;
  FocusNode? focusNode;
  String? imgName;

  EditBlock.text(String text)
      : type = 'text',
        ctrl = TextEditingController(text: text),
        focusNode = FocusNode();

  EditBlock.image(String name)
      : type = 'image',
        imgName = name;

  void dispose() {
    ctrl?.dispose();
    focusNode?.dispose();
  }
}

class WritePage extends StatefulWidget {
  final VoidCallback onSaved;

  const WritePage({super.key, required this.onSaved});

  @override
  State<WritePage> createState() => WritePageState();
}

class WritePageState extends State<WritePage> {
  /// 0=写信，1=抽张卡，2=奇怪的感觉
  int _modeIndex = 0;

  LetterTemplate _tpl = kTemplates[0];
  MoodItem _mood = kMoods[0];
  final List<EditBlock> _blocks = [EditBlock.text('')];
  EditBlock? _focusedBlock;
  bool _showEmoji = false;
  bool _showImgPicker = false;

  // 抽卡与感觉模式共享的「可选附言 + 附加照片」
  final TextEditingController _extraNoteCtrl = TextEditingController();
  final List<String> _extraPhotos = [];
  PromptCard? _pickedCard;
  final List<String> _selectedTags = [];

  // 感觉标签展示控制（不再只显示前 16 个）
  int _tagWindowStart = 0;
  bool _showAllTags = false;

  // 可选「未来定时启封」时间戳（毫秒），null 表示随时可拆
  int? _unlockAt;

  // 草稿自动保存防抖
  Timer? _draftTimer;
  bool _restoringDraft = false;

  final ImagePicker _picker = ImagePicker();
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _attachBlockListener(_blocks.first);
    _extraNoteCtrl.addListener(_scheduleDraftSave);
    _restoreDraft();
  }

  void _attachBlockListener(EditBlock b) {
    b.ctrl?.addListener(_scheduleDraftSave);
  }

  bool get _hasContent {
    for (final b in _blocks) {
      if (b.type == 'text' && b.ctrl!.text.trim().isNotEmpty) return true;
      if (b.type == 'image') return true;
    }
    if (_extraNoteCtrl.text.trim().isNotEmpty) return true;
    if (_extraPhotos.isNotEmpty) return true;
    if (_pickedCard != null) return true;
    if (_selectedTags.isNotEmpty) return true;
    if (_unlockAt != null) return true;
    return false;
  }

  void _scheduleDraftSave() {
    if (_restoringDraft) return;
    _draftTimer?.cancel();
    _draftTimer = Timer(const Duration(milliseconds: 500), () async {
      if (!_hasContent) {
        await LetterDb.clearDraft();
        return;
      }
      final blockMaps = _blocks.map((b) {
        if (b.type == 'text') {
          return {'type': 'text', 'content': b.ctrl!.text};
        }
        return {'type': 'image', 'content': b.imgName ?? ''};
      }).toList();
      await LetterDb.saveDraft({
        'mode_index': _modeIndex,
        'tpl': _tpl.id,
        'mood_text': _mood.text,
        'blocks': blockMaps,
        'extra_note': _extraNoteCtrl.text,
        'extra_photos': List<String>.from(_extraPhotos),
        'card_id': _pickedCard?.id,
        'selected_tags': List<String>.from(_selectedTags),
        'unlock_at': _unlockAt,
      });
    });
  }

  Future<void> _restoreDraft() async {
    final d = await LetterDb.loadDraft();
    if (d == null || !mounted) return;
    _restoringDraft = true;
    try {
      setState(() {
        _modeIndex = ((d['mode_index'] as num?)?.toInt() ?? 0).clamp(0, 2);
        final tplId = d['tpl'] as String?;
        if (tplId != null) _tpl = tplById(tplId);
        final moodText = d['mood_text'] as String?;
        if (moodText != null) {
          _mood = kMoods.firstWhere((m) => m.text == moodText, orElse: () => kMoods[0]);
        }
        final rawBlocks = d['blocks'];
        if (rawBlocks is List && rawBlocks.isNotEmpty) {
          for (final b in _blocks) {
            b.dispose();
          }
          _blocks.clear();
          for (final item in rawBlocks) {
            if (item is Map) {
              if (item['type'] == 'image' && (item['content'] as String? ?? '').isNotEmpty) {
                final name = item['content'] as String;
                if (File(LetterDb.imageFilePath(name)).existsSync()) {
                  _blocks.add(EditBlock.image(name));
                }
              } else {
                final tb = EditBlock.text((item['content'] as String?) ?? '');
                _attachBlockListener(tb);
                _blocks.add(tb);
              }
            }
          }
          if (_blocks.isEmpty) {
            final tb = EditBlock.text('');
            _attachBlockListener(tb);
            _blocks.add(tb);
          }
        }
        _extraNoteCtrl.text = (d['extra_note'] as String?) ?? '';
        _extraPhotos.clear();
        final rawPhotos = d['extra_photos'];
        if (rawPhotos is List) {
          for (final p in rawPhotos) {
            if (p is String && File(LetterDb.imageFilePath(p)).existsSync()) {
              _extraPhotos.add(p);
            }
          }
        }
        final cardId = d['card_id'] as String?;
        if (cardId != null) {
          final matches = kPromptCards.where((c) => c.id == cardId);
          _pickedCard = matches.isNotEmpty ? matches.first : null;
        }
        _selectedTags.clear();
        final rawTags = d['selected_tags'];
        if (rawTags is List) {
          _selectedTags.addAll(rawTags.whereType<String>());
        }
        final uAt = (d['unlock_at'] as num?)?.toInt();
        if (uAt != null && uAt > DateTime.now().millisecondsSinceEpoch) {
          _unlockAt = uAt;
        }
      });
      if (_hasContent) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _showSnack(tr("已帮你恢复上次未寄出的草稿 ✍️"));
        });
      }
    } finally {
      _restoringDraft = false;
    }
  }

  @override
  void dispose() {
    _draftTimer?.cancel();
    for (final b in _blocks) {
      b.dispose();
    }
    _extraNoteCtrl.dispose();
    super.dispose();
  }

  void _showSnack(String msg) {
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

  void _insertEmoji(String emoji) {
    setState(() {
      _showEmoji = false;
      _showImgPicker = false;
      var target = _focusedBlock;
      if (target == null || target.type != 'text') {
        final b = EditBlock.text('');
        _attachBlockListener(b);
        _blocks.add(b);
        target = b;
      }
      final ctrl = target.ctrl!;
      final text = ctrl.text;
      int offset = ctrl.selection.baseOffset;
      if (offset < 0 || offset > text.length) offset = text.length;
      final newText = text.substring(0, offset) + emoji + text.substring(offset);
      ctrl.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: offset + emoji.length),
      );
      final focus = target.focusNode;
      if (focus != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) FocusScope.of(context).requestFocus(focus);
        });
      }
    });
  }

  void _insertImagesToBlocks(List<String> names) {
    setState(() {
      _showImgPicker = false;
      _showEmoji = false;
      for (final n in names) {
        _blocks.add(EditBlock.image(n));
      }
      final nb = EditBlock.text('');
      _attachBlockListener(nb);
      _blocks.add(nb);
    });
    _scheduleDraftSave();
    _showSnack(tr("已把图片贴进信里 🖼️"));
  }

  void _addExtraPhotos(List<String> names) {
    setState(() {
      _extraPhotos.addAll(names);
    });
    _scheduleDraftSave();
    _showSnack(tr("照片已贴好，不写文字也可以直接寄出 📷"));
  }

  Future<void> _pickFromGallery({required bool toExtra}) async {
    try {
      final List<XFile> files = await _picker.pickMultiImage(imageQuality: 85, maxWidth: 1280);
      if (files.isEmpty) return;
      final names = <String>[];
      for (final f in files) {
        names.add(await LetterDb.savePickedImage(f.path));
      }
      if (toExtra) {
        _addExtraPhotos(names);
      } else {
        _insertImagesToBlocks(names);
      }
    } catch (e) {
      _showSnack(trp("选图失败：{0}", [e]));
    }
  }

  Future<void> _takePhoto({required bool toExtra}) async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1600,
      );
      if (photo == null) return;
      final name = await LetterDb.savePickedImage(photo.path);
      if (toExtra) {
        _addExtraPhotos([name]);
      } else {
        _insertImagesToBlocks([name]);
      }
    } on PlatformException catch (e) {
      if (e.code.toLowerCase().contains('denied') || e.code.toLowerCase().contains('permission')) {
        _showSnack(tr("相机权限没开哦：在手机「设置 → 应用 → 往日来信 → 权限」里允许相机，或在相册插图"));
      } else {
        _showSnack(trp("拍照未完成：{0}", [e.message ?? e.code]));
      }
    } catch (_) {
      _showSnack(tr("已取消拍照"));
    }
  }

  Future<void> _pickBuiltinSticker(String assetName) async {
    final name = await LetterDb.saveBuiltinSticker(assetName);
    _insertImagesToBlocks([name]);
  }

  void _addParagraph() {
    setState(() {
      _showEmoji = false;
      _showImgPicker = false;
      final b = EditBlock.text('');
      _attachBlockListener(b);
      _blocks.add(b);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && b.focusNode != null) FocusScope.of(context).requestFocus(b.focusNode!);
      });
    });
    _scheduleDraftSave();
  }

  void _drawCard() {
    HapticFeedback.selectionClick();
    final available = kPromptCards.where((c) => c.id != _pickedCard?.id).toList();
    setState(() => _pickedCard = available[_random.nextInt(available.length)]);
    _scheduleDraftSave();
  }

  void _randomFeelings() {
    HapticFeedback.selectionClick();
    final shuffled = List<String>.from(localizedFeelings())..shuffle(_random);
    setState(() {
      _selectedTags.clear();
      _selectedTags.addAll(shuffled.take(3));
    });
    _scheduleDraftSave();
  }

  Future<void> _addCustomFeelingTag() async {
    final ctrl = TextEditingController();
    final res = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.paper,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(tr("写一个自己的感觉词"), style: TextStyle(fontFamily: kFontFamily, color: AppColors.ink)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          maxLength: 18,
          style: const TextStyle(fontFamily: kFontFamily, fontSize: 16, color: AppColors.ink),
          decoration: InputDecoration(
            hintText: tr("比如：像烤焦的吐司边"),
            hintStyle: TextStyle(fontFamily: kFontFamily, color: Color(0xFFB7A794)),
          ),
          onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr("算了"), style: TextStyle(color: AppColors.muted))),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent, foregroundColor: Colors.white),
            child: Text(tr("放进去")),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (res != null && res.isNotEmpty && mounted) {
      HapticFeedback.selectionClick();
      setState(() {
        if (!_selectedTags.contains(res)) _selectedTags.add(res);
      });
      _scheduleDraftSave();
    }
  }

  void _openUnlockPicker() {
    final now = DateTime.now();
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.paper,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr("设置未来启封日期"), style: TextStyle(fontFamily: kFontFamily, fontSize: 21, color: AppColors.ink)),
                const SizedBox(height: 4),
                Text(tr("设了日期后，这封信会封存到那天再启封（也不会提前被随机拆到）"), style: TextStyle(fontSize: 12, color: AppColors.muted)),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _unlockOptionChip(ctx, tr("随时可拆（默认）"), null),
                    _unlockOptionChip(ctx, tr("7 天后"), DateTime(now.year, now.month, now.day + 7)),
                    _unlockOptionChip(ctx, tr("1 个月后"), DateTime(now.year, now.month + 1, now.day)),
                    _unlockOptionChip(ctx, tr("半年后"), DateTime(now.year, now.month + 6, now.day)),
                    _unlockOptionChip(ctx, tr("1 年后"), DateTime(now.year + 1, now.month, now.day)),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      Navigator.pop(ctx);
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _unlockAt != null
                            ? DateTime.fromMillisecondsSinceEpoch(_unlockAt!)
                            : DateTime(now.year, now.month + 1, now.day),
                        firstDate: DateTime(now.year, now.month, now.day + 1),
                        lastDate: DateTime(now.year + 20, 12, 31),
                      );
                      if (picked != null && mounted) {
                        HapticFeedback.selectionClick();
                        setState(() => _unlockAt = picked.millisecondsSinceEpoch);
                        _scheduleDraftSave();
                      }
                    },
                    icon: const Icon(Icons.calendar_today_outlined, size: 16),
                    label: Text(tr("自选一个未来的日期…")),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.accent,
                      side: const BorderSide(color: AppColors.accent),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _unlockOptionChip(BuildContext ctx, String label, DateTime? targetDate) {
    final ts = targetDate?.millisecondsSinceEpoch;
    final active = (ts == null && _unlockAt == null) ||
        (ts != null && _unlockAt != null && fmtDate(ts) == fmtDate(_unlockAt!));
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        Navigator.pop(ctx);
        setState(() => _unlockAt = ts);
        _scheduleDraftSave();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFFBE9E4) : const Color(0xFFFFFDF8),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: active ? AppColors.accent : AppColors.line),
        ),
        child: Text(label, style: TextStyle(fontSize: 13, color: active ? AppColors.accent : AppColors.ink)),
      ),
    );
  }

  Future<void> _confirmAndReset() async {
    if (!_hasContent) {
      _resetEditor();
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.paper,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(tr("清空当前草稿？"), style: TextStyle(fontFamily: kFontFamily, color: AppColors.ink)),
        content: Text(tr("还没寄出的文字和图片都会清空，换一张全新的信纸。"), style: TextStyle(fontSize: 14, height: 1.6, color: Color(0xFF6F6051))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr("继续写"), style: TextStyle(color: AppColors.muted))),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent, foregroundColor: Colors.white),
            child: Text(tr("确认清空")),
          ),
        ],
      ),
    );
    if (ok == true) _resetEditor();
  }

  void _resetEditor({bool notify = true}) {
    _draftTimer?.cancel();
    setState(() {
      for (final b in _blocks) {
        b.dispose();
      }
      _blocks.clear();
      final nb = EditBlock.text('');
      _attachBlockListener(nb);
      _blocks.add(nb);
      _extraNoteCtrl.clear();
      _extraPhotos.clear();
      _pickedCard = null;
      _selectedTags.clear();
      _unlockAt = null;
      _showEmoji = false;
      _showImgPicker = false;
    });
    LetterDb.clearDraft().then((_) => LetterDb.cleanupUnusedImages());
    if (notify) _showSnack(tr("已换一张干净信纸"));
  }

  Future<void> _sealAndSave() async {
    final List<LetterBlock> out = [];
    String kind = 'letter';
    Map<String, dynamic> extra = {};
    Color ritualPaperColor = _tpl.paperColor;
    String ritualTitle = '';

    if (_modeIndex == 0) {
      for (final b in _blocks) {
        if (b.type == 'text') {
          final t = b.ctrl!.text.trim();
          if (t.isNotEmpty) out.add(LetterBlock(type: 'text', content: t));
        } else if (b.imgName != null) {
          out.add(LetterBlock(type: 'image', content: b.imgName!));
        }
      }
      if (out.isEmpty) {
        _showSnack(tr("哪怕一张照片、或去抽张灵感卡都好，不用空手封哦"));
        return;
      }
    } else if (_modeIndex == 1) {
      kind = 'card';
      if (_pickedCard == null) {
        _drawCard();
        _showSnack(tr("先帮你抽好了一张灵感卡，喜欢就可以直接封好寄出！"));
        return;
      }
      extra = {
        'card_id': _pickedCard!.id,
        'card_title': _pickedCard!.title,
        'card_prompt': _pickedCard!.prompt,
        'card_emoji': _pickedCard!.emoji,
        'card_color': _pickedCard!.color,
      };
      ritualPaperColor = Color(_pickedCard!.color).withValues(alpha: 0.18);
      ritualTitle = _pickedCard!.title;
      final note = _extraNoteCtrl.text.trim();
      if (note.isNotEmpty) out.add(LetterBlock(type: 'text', content: note));
      for (final p in _extraPhotos) {
        out.add(LetterBlock(type: 'image', content: p));
      }
    } else {
      kind = 'mood_piece';
      final note = _extraNoteCtrl.text.trim();
      if (_selectedTags.isEmpty && note.isEmpty && _extraPhotos.isEmpty) {
        _showSnack(tr("点一两个感觉标签、或随手拍张照片就能寄，不必写出完整句子"));
        return;
      }
      extra = {'tags': List<String>.from(_selectedTags)};
      ritualPaperColor = const Color(0xFFF9F0DC);
      ritualTitle = '一种奇怪的感觉';
      if (note.isNotEmpty) out.add(LetterBlock(type: 'text', content: note));
      for (final p in _extraPhotos) {
        out.add(LetterBlock(type: 'image', content: p));
      }
    }

    if (_unlockAt != null) {
      extra['unlock_at'] = _unlockAt;
    }

    final letter = Letter(
      id: 'l_${DateTime.now().millisecondsSinceEpoch}_${_random.nextInt(9999)}',
      createdAt: DateTime.now().millisecondsSinceEpoch,
      moodIcon: _mood.icon,
      moodText: _mood.text,
      tpl: _tpl.id,
      blocks: out,
      kind: kind,
      extra: extra,
    );

    // 1. 先播放寄信仪式动画（折信→盖火漆→飞进邮箱）
    await showSendRitual(context, paperColor: ritualPaperColor, cardTitle: ritualTitle);
    if (!mounted) return;

    // 2. 落库并入箱
    await LetterDb.insertLetter(letter);
    final isLocked = letter.isTimeLocked;
    _resetEditor(notify: false);
    _showSnack(isLocked ? trp("定时信已封存，静待 {0} 启封 ⏳", [fmtDate(letter.unlockAt!)]) : tr("信件已封好，投进你的邮箱了 📮"));
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final weeks = Lang.isEn ? ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"] : ["一", "二", "三", "四", "五", "六", "日"];
    final weekStr = weeks[now.weekday - 1];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tr("记一点今天"), style: TextStyle(fontFamily: kFontFamily, fontSize: 27, fontWeight: FontWeight.w600, letterSpacing: 2)),
                  const SizedBox(height: 4),
                  Text(trp("{0}月{1}日 · 星期{2} · 不强迫写字，想怎么记都行", [now.month, now.day, weekStr]), style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                ],
              ),
              OutlinedButton(
                onPressed: _confirmAndReset,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.line),
                  backgroundColor: const Color(0xFFFFFDF8),
                  foregroundColor: const Color(0xFF7B6855),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
                child: Text(tr("清空"), style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // 三模式切换胶囊
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(color: const Color(0xFFECE3D3), borderRadius: BorderRadius.circular(24)),
            child: Row(
              children: [
                _modeTab(0, tr("✍️ 写信")),
                _modeTab(1, tr("🃏 抽张卡")),
                _modeTab(2, tr("🫧 奇怪的感觉")),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // 心情小戳（三模式通用）
          Wrap(
            spacing: 7,
            runSpacing: 7,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(tr("此刻心情："), style: TextStyle(fontSize: 12, color: AppColors.muted)),
              ...kMoods.map((m) {
                final active = m.text == _mood.text;
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _mood = m);
                    _scheduleDraftSave();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: active ? const Color(0xFFFBE9E4) : const Color(0xD9FFFDF8),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: active ? AppColors.accent : AppColors.line),
                    ),
                    child: Text('${m.icon} ${moodLabel(m.icon, m.text)}', style: TextStyle(fontSize: 12, color: active ? AppColors.accent : const Color(0xFF6B5B4C))),
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 14),
          if (_modeIndex == 0) ...[
            _buildTplSelector(),
            const SizedBox(height: 10),
            _buildLetterEditor(),
          ] else if (_modeIndex == 1) ...[
            _buildCardDrawer(),
          ] else ...[
            _buildFeelingMixer(),
          ],
        ],
      ),
    );
  }

  Widget _modeTab(int idx, String label) {
    final active = _modeIndex == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _modeIndex = idx);
          _scheduleDraftSave();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? AppColors.paper : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            boxShadow: active ? const [BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 2))] : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(fontSize: 13, fontWeight: active ? FontWeight.w600 : FontWeight.normal, color: active ? AppColors.accent : const Color(0xFF7B6855)),
          ),
        ),
      ),
    );
  }

  Widget _buildTplSelector() {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: kTemplates.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final t = kTemplates[i];
          final active = t.id == _tpl.id;
          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _tpl = t);
              _scheduleDraftSave();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: active ? AppColors.accent : const Color(0xFFFFFDF8),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: active ? AppColors.accent : AppColors.line),
              ),
              child: Text(tplLabel(t.id), style: TextStyle(fontSize: 12.5, color: active ? Colors.white : AppColors.muted)),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLetterEditor() {
    return PaperContainer(
      tpl: _tpl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(fmtDate(DateTime.now().millisecondsSinceEpoch), style: const TextStyle(fontFamily: kFontFamily, fontSize: 15, color: Color(0xFF6E5C4B))),
              Text('${_mood.icon} ${moodLabel(_mood.icon, _mood.text)}', style: const TextStyle(fontSize: 12, color: AppColors.accent)),
            ],
          ),
          const SizedBox(height: 10),
          ..._buildBlockWidgets(),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _toolChip(tr("📷 拍照"), () => _takePhoto(toExtra: false)),
              _toolChip(tr("🖼️ 相册插图"), () => _pickFromGallery(toExtra: false)),
              _toolChip(tr("🌷 美图贴纸"), () => setState(() {
                _showImgPicker = !_showImgPicker;
                _showEmoji = false;
              })),
              _toolChip(tr("😊 表情"), () => setState(() {
                _showEmoji = !_showEmoji;
                _showImgPicker = false;
              })),
              _toolChip(tr("✍️ 分段"), _addParagraph),
            ],
          ),
          if (_showEmoji) ...[
            const SizedBox(height: 10),
            _emojiPanel(),
          ],
          if (_showImgPicker) ...[
            const SizedBox(height: 10),
            _stickerPanel(toExtra: false),
          ],
          const SizedBox(height: 16),
          _sendButton(),
        ],
      ),
    );
  }

  List<Widget> _buildBlockWidgets() {
    return List.generate(_blocks.length, (idx) {
      final b = _blocks[idx];
      if (b.type == 'text') {
        return Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: b.ctrl,
                  focusNode: b.focusNode,
                  onTap: () => _focusedBlock = b,
                  maxLines: null,
                  keyboardType: TextInputType.multiline,
                  style: const TextStyle(fontFamily: kFontFamily, fontSize: 19, height: 1.8, color: AppColors.ink),
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: idx == 0 ? tr("写点什么吧；不想写字，下面还有抽卡和拍照…") : '',
                    hintStyle: const TextStyle(fontFamily: kFontFamily, fontSize: 17, color: Color(0xFFB7A794)),
                    contentPadding: const EdgeInsets.symmetric(vertical: 4),
                  ),
                ),
              ),
              if (_blocks.length > 1)
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _blocks.removeAt(idx);
                      b.dispose();
                    });
                    _scheduleDraftSave();
                  },
                  child: const Padding(padding: EdgeInsets.only(left: 6, top: 4), child: Icon(Icons.close, size: 16, color: Color(0xFFC4B5A3))),
                ),
            ],
          ),
        );
      } else {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.file(File(LetterDb.imageFilePath(b.imgName!)), width: double.infinity, fit: BoxFit.fitWidth),
              ),
              Positioned(
                top: 6, right: 6,
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _blocks.removeAt(idx);
                      b.dispose();
                    });
                    _scheduleDraftSave();
                  },
                  child: Container(width: 26, height: 26, decoration: const BoxDecoration(color: Color(0x73000000), shape: BoxShape.circle), child: const Icon(Icons.close, size: 16, color: Colors.white)),
                ),
              ),
            ],
          ),
        );
      }
    });
  }

  // ============ 模式 2：抽张卡 ============
  Widget _buildCardDrawer() {
    final card = _pickedCard;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (card == null)
          GestureDetector(
            onTap: _drawCard,
            child: Container(
              height: 230,
              decoration: BoxDecoration(
                gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFCF7EC), Color(0xFFF2E5D0)]),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFDCCBB2)),
                boxShadow: [BoxShadow(color: Color(0x14624A2D), blurRadius: 20, offset: Offset(0, 8))],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('🎴', style: TextStyle(fontSize: 52)),
                  SizedBox(height: 14),
                  Text(tr("抽一张今日灵感卡"), style: TextStyle(fontFamily: kFontFamily, fontSize: 22, color: AppColors.ink)),
                  SizedBox(height: 6),
                  Text(tr("抽到就直接能寄 · 一个字不写也可以"), style: TextStyle(fontSize: 12.5, color: AppColors.muted)),
                ],
              ),
            ),
          )
        else
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 320),
            child: Container(
              key: ValueKey(card.id),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: [Color(card.color).withValues(alpha: 0.16), Color(card.color).withValues(alpha: 0.32)],
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Color(card.color).withValues(alpha: 0.55), width: 1.5),
                boxShadow: const [BoxShadow(color: Color(0x1A624A2D), blurRadius: 22, offset: Offset(0, 8))],
              ),
              child: Column(
                children: [
                  Text(card.emoji, style: const TextStyle(fontSize: 46)),
                  const SizedBox(height: 10),
                  Text(card.displayTitle, style: TextStyle(fontFamily: kFontFamily, fontSize: 24, fontWeight: FontWeight.w600, color: Color(card.color).withValues(alpha: 0.95))),
                  const SizedBox(height: 14),
                  Container(width: 40, height: 1.5, color: Color(card.color).withValues(alpha: 0.4)),
                  const SizedBox(height: 14),
                  Text(card.displayPrompt, textAlign: TextAlign.center, style: const TextStyle(fontFamily: kFontFamily, fontSize: 17.5, height: 1.75, color: AppColors.ink)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _drawCard,
                        icon: const Icon(Icons.refresh, size: 16),
                        label: Text(tr("换一张"), style: TextStyle(fontSize: 12.5)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.muted,
                          side: const BorderSide(color: AppColors.line),
                          backgroundColor: const Color(0x99FFFDF8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 14),
        _optionalExtraBox(toExtra: true, hint: tr("想顺着这张卡多写两句吗？（完全可空，不写也能寄）")),
        const SizedBox(height: 14),
        _sendButton(label: tr("把这张卡封好寄出 🎴")),
      ],
    );
  }

  // ============ 模式 3：奇怪的感觉 ============
  Widget _buildFeelingMixer() {
    final List<String> visibleTags;
    if (_showAllTags) {
      visibleTags = kFeelingTags;
    } else {
      visibleTags = List.generate(16, (i) => kFeelingTags[(_tagWindowStart + i) % kFeelingTags.length]);
    }
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
        boxShadow: const [BoxShadow(color: Color(0x12624A2D), blurRadius: 20, offset: Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tr("现在的感觉像什么？"), style: TextStyle(fontFamily: kFontFamily, fontSize: 20, color: AppColors.ink)),
          const SizedBox(height: 4),
          Text(tr("不用把它说清楚。点几个有共鸣的比喻，或者自己写一个。"), style: TextStyle(fontSize: 12, color: AppColors.muted)),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 64),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: const Color(0xFFF4ECE0), borderRadius: BorderRadius.circular(12)),
            child: _selectedTags.isEmpty
                ? Center(child: Text(tr("（还没选标签，点下面的词或点「随机来一组」）"), style: TextStyle(fontSize: 12, color: Color(0xFFAA9A88))))
                : Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: _selectedTags.map((tag) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(color: const Color(0xFFFFFDF8), borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFD9C6AD))),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(tag, style: const TextStyle(fontFamily: kFontFamily, fontSize: 14, color: AppColors.ink)),
                            const SizedBox(width: 4),
                            GestureDetector(
                              onTap: () {
                                setState(() => _selectedTags.remove(tag));
                                _scheduleDraftSave();
                              },
                              child: const Icon(Icons.close, size: 13, color: AppColors.muted),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _randomFeelings,
                  icon: const Icon(Icons.shuffle, size: 15),
                  label: Text(tr("随机 3 个"), style: TextStyle(fontSize: 12.5)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.accent,
                    side: const BorderSide(color: Color(0x66B85C4A)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _showAllTags = false;
                    _tagWindowStart = (_tagWindowStart + 16) % kFeelingTags.length;
                  });
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF7B6855),
                  side: const BorderSide(color: AppColors.line),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                child: Text(tr("换一批"), style: TextStyle(fontSize: 12.5)),
              ),
              const SizedBox(width: 6),
              OutlinedButton(
                onPressed: () => setState(() => _showAllTags = !_showAllTags),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF7B6855),
                  side: const BorderSide(color: AppColors.line),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                child: Text(_showAllTags ? tr("收起") : trp("全部({0})", [kFeelingTags.length]), style: const TextStyle(fontSize: 12.5)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              ...visibleTags.map((tag) {
                final selected = _selectedTags.contains(tag);
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() {
                      if (selected) {
                        _selectedTags.remove(tag);
                      } else {
                        _selectedTags.add(tag);
                      }
                    });
                    _scheduleDraftSave();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: selected ? const Color(0xFFFBE9E4) : const Color(0xFFFFFDF8),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: selected ? AppColors.accent : AppColors.line),
                    ),
                    child: Text(tag, style: TextStyle(fontFamily: kFontFamily, fontSize: 13, color: selected ? AppColors.accent : const Color(0xFF5C4D3E))),
                  ),
                );
              }),
              GestureDetector(
                onTap: _addCustomFeelingTag,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5ECE0),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFD4C1A9)),
                  ),
                  child: Text(tr("＋ 自己写一个"), style: TextStyle(fontFamily: kFontFamily, fontSize: 13, color: AppColors.accent)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _optionalExtraBox(toExtra: true, hint: tr("想补一句画面吗？比如「像下午三点阳光照在空教室桌上那种空」…（可不写）")),
          const SizedBox(height: 16),
          _sendButton(label: tr("把这份感觉封好寄出 🫧")),
        ],
      ),
    );
  }

  // 抽卡/感觉模式共用的附加文字与照片框
  Widget _optionalExtraBox({required bool toExtra, required String hint}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: const Color(0xFFFFFDF8), borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.line)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _extraNoteCtrl,
            maxLines: null,
            style: const TextStyle(fontFamily: kFontFamily, fontSize: 17, height: 1.7, color: AppColors.ink),
            decoration: InputDecoration(
              isDense: true,
              border: InputBorder.none,
              hintText: hint,
              hintStyle: const TextStyle(fontFamily: kFontFamily, fontSize: 14.5, color: Color(0xFFB7A794)),
            ),
          ),
          if (_extraPhotos.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(_extraPhotos.length, (i) {
                return Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(File(LetterDb.imageFilePath(_extraPhotos[i])), width: 84, height: 84, fit: BoxFit.cover),
                    ),
                    Positioned(
                      top: 2, right: 2,
                      child: GestureDetector(
                        onTap: () {
                          setState(() => _extraPhotos.removeAt(i));
                          _scheduleDraftSave();
                        },
                        child: Container(width: 20, height: 20, decoration: const BoxDecoration(color: Color(0x99000000), shape: BoxShape.circle), child: const Icon(Icons.close, size: 13, color: Colors.white)),
                      ),
                    ),
                  ],
                );
              }),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              _toolChip(tr("📷 随手拍"), () => _takePhoto(toExtra: toExtra)),
              const SizedBox(width: 8),
              _toolChip(tr("🖼️ 从相册加图"), () => _pickFromGallery(toExtra: toExtra)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _emojiPanel() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: const Color(0xFFFFFDF8), borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.line)),
      child: GridView.count(
        crossAxisCount: 6,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
        children: kEmojis.map((e) => GestureDetector(onTap: () => _insertEmoji(e), child: Center(child: Text(e, style: const TextStyle(fontSize: 25))))).toList(),
      ),
    );
  }

  Widget _stickerPanel({required bool toExtra}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: const Color(0xFFFFFDF8), borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.line)),
      child: Column(
        children: [
          Row(
            children: kPresetStickers.map((name) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: GestureDetector(
                    onTap: () => _pickBuiltinSticker(name),
                    child: ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.asset('assets/images/$name', height: 90, fit: BoxFit.cover)),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
          Text(tr("点上方美图贴进信里，或点「相册插图」选自己手机里的照片"), style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
        ],
      ),
    );
  }

  Widget _toolChip(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(color: const Color(0xFFFFFDF8), borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.line)),
        child: Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF6B5B4C)),
        ),
      ),
    );
  }

  Widget _sendButton({String label = '封好寄出 📮'}) {
    final unlockText = _unlockAt == null ? tr("⏳ 随时可拆（点此可设未来定时启封）") : trp("⏳ 封存至 {0} 启封", [fmtDate(_unlockAt!)]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          onTap: _openUnlockPicker,
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: _unlockAt != null ? const Color(0xFFFBE9E4) : const Color(0xFFF5EFE3),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _unlockAt != null ? AppColors.accent : AppColors.line),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    unlockText,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: _unlockAt != null ? AppColors.accent : const Color(0xFF7B6855),
                      fontWeight: _unlockAt != null ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right, size: 16, color: _unlockAt != null ? AppColors.accent : AppColors.muted),
              ],
            ),
          ),
        ),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: _sealAndSave,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            ),
            child: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: 1)),
          ),
        ),
      ],
    );
  }
}
