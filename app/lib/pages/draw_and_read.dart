import 'package:letters_app/data/cards_pool.dart';
import 'package:letters_app/l10n/strings.dart';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;

import '../data/letter_db.dart';
import '../models/letter.dart';
import '../ui/letter_widgets.dart';
import '../ui/theme.dart';

/// 逐段墨迹浮现包装器：打开信纸后每段按延迟依次淡入并轻轻上浮
class StaggeredItem extends StatefulWidget {
  final int index;
  final Widget child;
  const StaggeredItem({super.key, required this.index, required this.child});

  @override
  State<StaggeredItem> createState() => _StaggeredItemState();
}

class _StaggeredItemState extends State<StaggeredItem> {
  bool _show = false;

  @override
  void initState() {
    super.initState();
    final delay = 160 + widget.index * 180;
    Future.delayed(Duration(milliseconds: delay), () {
      if (mounted) setState(() => _show = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _show ? 1 : 0,
      duration: const Duration(milliseconds: 460),
      curve: Curves.easeOut,
      child: AnimatedSlide(
        offset: _show ? Offset.zero : const Offset(0, 0.05),
        duration: const Duration(milliseconds: 460),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

class DrawPage extends StatefulWidget {
  final int version;
  final void Function(int tabIndex) onSwitchTab;

  const DrawPage({super.key, this.version = 0, required this.onSwitchTab});

  @override
  State<DrawPage> createState() => _DrawPageState();
}

class _DrawPageState extends State<DrawPage> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  bool _busy = false;
  String? _lastDrawnId;
  String _poolHint = '正在看看邮箱里有哪些信…';

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 880));
    _refreshPoolHint();
  }

  @override
  void didUpdateWidget(covariant DrawPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.version != widget.version) _refreshPoolHint();
  }

  Future<void> _refreshPoolHint() async {
    final settings = await LetterDb.loadSettings();
    final minDays = (settings['draw_min_days'] as num?)?.toInt() ?? 7;
    final all = await LetterDb.getAllLetters();
    final eligible = all.where((l) => l.isEligibleForDraw).length;
    final cutoff = DateTime.now().millisecondsSinceEpoch - minDays * 86400000;
    final mature = minDays <= 0
        ? eligible
        : all.where((l) => l.isEligibleForDraw && l.createdAt <= cutoff).length;
    if (mounted) {
      setState(() {
        if (eligible == 0) {
          _poolHint = '暂时没有可随机拆的信\n（可去信封菜单里开启「允许随缘拆」，或先写一封）';
        } else if (minDays <= 0) {
          _poolHint = '随机池里有 $eligible 封信（当前设为不限天数）\n随时拆开，和过去的自己打个照面';
        } else {
          _poolHint = '随机池里有 $mature 封满 $minDays 天的信（共 $eligible 封可随机）\n刚写下的心事，留给时间慢慢发酵（可在邮箱 ⚙️ 调整天数）';
        }
      });
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _triggerDraw() async {
    if (_busy) return;
    _busy = true;
    HapticFeedback.mediumImpact();
    _ctrl.forward(from: 0);
    await Future.delayed(const Duration(milliseconds: 880));
    final res = await LetterDb.pickRandomLetter(excludeId: _lastDrawnId);
    final letter = res['letter'] as Letter?;
    final minDays = (res['minDays'] as int?) ?? 7;
    if (letter != null && mounted) {
      _lastDrawnId = letter.id;
      if (res['fallback'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(trp("满 {0} 天的信还不够，先从可拆的信里抽一封给你", [minDays]), style: const TextStyle(fontSize: 12.5)),
            backgroundColor: const Color(0xE632261C),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ReadLetterPage(
            letter: letter,
            fromDraw: true,
            onGoBox: () => widget.onSwitchTab(1),
          ),
        ),
      );
      if (mounted) _refreshPoolHint();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr("没有可随机拆的信哦：检查是否有信被设为「不参与随机」或「藏起来」"), style: TextStyle(fontSize: 12.5)),
          backgroundColor: Color(0xE632261C),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
    if (mounted) _ctrl.reset();
    _busy = false;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tr("随缘拆信"), style: TextStyle(fontFamily: kFontFamily, fontSize: 28, fontWeight: FontWeight.w600, letterSpacing: 2)),
          const SizedBox(height: 4),
          Text(tr("在某个平常的日子，和过去的自己重逢"), style: TextStyle(color: AppColors.muted, fontSize: 12.5)),
          const SizedBox(height: 36),
          Center(
            child: GestureDetector(
              onTap: _triggerDraw,
              child: SizedBox(
                width: 290,
                height: 230,
                child: AnimatedBuilder(
                  animation: _ctrl,
                  builder: (context, child) {
                    final t = _ctrl.value;
                    // 0~0.28：火漆裂开；0.18~0.78：翻盖弹性开启；0.45~1.0：信纸抽出
                    final crackT = Curves.easeIn.transform((t / 0.32).clamp(0.0, 1.0));
                    final flapT = Curves.easeOutBack.transform(((t - 0.18) / 0.55).clamp(0.0, 1.0));
                    final pullT = Curves.easeOut.transform(((t - 0.42) / 0.58).clamp(0.0, 1.0));
                    final sealVisible = (1 - crackT * 2.2).clamp(0.0, 1.0);

                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned(
                          bottom: 12, left: 0, right: 0,
                          child: Container(
                            height: 172,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFF6EFE2), Color(0xFFEBE0CC)]),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFFD8CAB4)),
                              boxShadow: const [BoxShadow(color: Color(0x295A4123), blurRadius: 30, offset: Offset(0, 16))],
                            ),
                          ),
                        ),
                        // 信封左下小字
                        Positioned(
                          bottom: 24, left: 18,
                          child: Text(tr("To：未来的我"), style: TextStyle(fontFamily: kFontFamily, fontSize: 13.5, color: const Color(0xFF8A7663).withValues(alpha: (1 - pullT).clamp(0.0, 1.0)))),
                        ),
                        // 信封里的信纸预览
                        Positioned(
                          left: 18, right: 18, bottom: 26,
                          child: Transform.translate(
                            offset: Offset(0, -155 * pullT),
                            child: Opacity(
                              opacity: t < 0.4 ? (0.85 + 0.15 * (1 - t)) : 1.0,
                              child: Container(
                                height: 154,
                                decoration: BoxDecoration(
                                  color: AppColors.paper,
                                  borderRadius: BorderRadius.circular(6),
                                  boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 8, offset: Offset(0, 3))],
                                ),
                                padding: const EdgeInsets.all(14),
                                child: Text(tr("Dear 未来的我\n\n当你拆开这封信的时候……"), style: TextStyle(fontFamily: kFontFamily, fontSize: 13.5, color: Color(0xFF9A8773), height: 1.75)),
                              ),
                            ),
                          ),
                        ),
                        // 信封下口袋前挡片（让信纸从信封里穿出来有层次）
                        Positioned(
                          bottom: 12, left: 0, right: 0,
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(10)),
                            child: SizedBox(
                              height: 112,
                              child: CustomPaint(painter: _PocketPainter()),
                            ),
                          ),
                        ),
                        // 3D 翻盖
                        Positioned(
                          top: 46, left: 0,
                          child: Transform(
                            transform: Matrix4.identity()
                              ..setEntry(3, 2, 0.0012)
                              ..rotateX(pi * 0.92 * flapT.clamp(0.0, 1.4)),
                            alignment: Alignment.topCenter,
                            child: SizedBox(
                              width: 290,
                              height: 100,
                              child: ClipPath(
                                clipper: TriangleClipper(),
                                child: Container(
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFEFE5D3), Color(0xFFE5D8C1)]),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        // 火漆裂开两半 + 蜡屑飞散
                        Positioned(
                          top: 94,
                          child: SizedBox(
                            width: 110, height: 110,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // 左半火漆
                                Opacity(
                                  opacity: crackT > 0 ? (1 - crackT).clamp(0.0, 1.0) : 1,
                                  child: Transform.translate(
                                    offset: Offset(-46 * crackT, 30 * crackT * crackT),
                                    child: Transform.rotate(
                                      angle: -0.9 * crackT,
                                      child: ClipRect(
                                        clipper: const _HalfClipper(isLeft: true),
                                        child: Opacity(opacity: sealVisible, child: const WaxSeal(size: 68)),
                                      ),
                                    ),
                                  ),
                                ),
                                // 右半火漆
                                Opacity(
                                  opacity: crackT > 0 ? (1 - crackT).clamp(0.0, 1.0) : 1,
                                  child: Transform.translate(
                                    offset: Offset(46 * crackT, 30 * crackT * crackT),
                                    child: Transform.rotate(
                                      angle: 0.9 * crackT,
                                      child: ClipRect(
                                        clipper: const _HalfClipper(isLeft: false),
                                        child: Opacity(opacity: sealVisible, child: const WaxSeal(size: 68)),
                                      ),
                                    ),
                                  ),
                                ),
                                // 裂开的蜡屑小粒
                                if (crackT > 0.05 && crackT < 1)
                                  ...List.generate(6, (i) {
                                    final angle = i * pi / 3 + 0.3;
                                    final r = 34 * crackT;
                                    return Transform.translate(
                                      offset: Offset(cos(angle) * r, sin(angle) * r + 14 * crackT * crackT),
                                      child: Opacity(
                                        opacity: (1 - crackT).clamp(0.0, 1.0),
                                        child: Container(width: 5, height: 5, decoration: const BoxDecoration(color: AppColors.wax1, shape: BoxShape.circle)),
                                      ),
                                    );
                                  }),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: SizedBox(
              width: 240,
              height: 46,
              child: ElevatedButton(
                onPressed: _triggerDraw,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: Colors.white,
                  elevation: 3,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                ),
                child: Text(tr("轻点火漆 · 拆一封信"), style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600)),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Center(
            child: Text(
              _poolHint,
              textAlign: TextAlign.center,
              style: const TextStyle(fontFamily: kFontFamily, fontSize: 14.5, color: Color(0xFF7D6A58), height: 1.8),
            ),
          ),
        ],
      ),
    );
  }
}

class _HalfClipper extends CustomClipper<Rect> {
  final bool isLeft;
  const _HalfClipper({required this.isLeft});

  @override
  Rect getClip(Size size) {
    if (isLeft) return Rect.fromLTWH(0, 0, size.width / 2, size.height);
    return Rect.fromLTWH(size.width / 2, 0, size.width / 2, size.height);
  }

  @override
  bool shouldReclip(covariant CustomClipper<Rect> oldClipper) => false;
}

class _PocketPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(0, h * 0.12)
      ..lineTo(w / 2, h * 0.68)
      ..lineTo(w, h * 0.12)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFFEFE5D4));
    canvas.drawLine(Offset(0, h * 0.12), Offset(w / 2, h * 0.68), Paint()..color = const Color(0x44B9A68A)..strokeWidth = 1);
    canvas.drawLine(Offset(w, h * 0.12), Offset(w / 2, h * 0.68), Paint()..color = const Color(0x44B9A68A)..strokeWidth = 1);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ReadLetterPage extends StatefulWidget {
  final Letter letter;
  final bool fromDraw;
  final VoidCallback? onGoBox;

  const ReadLetterPage({super.key, required this.letter, required this.fromDraw, this.onGoBox});

  @override
  State<ReadLetterPage> createState() => _ReadLetterPageState();
}

class _ReadLetterPageState extends State<ReadLetterPage> {
  late Letter _letter;
  bool _deleting = false;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    _letter = widget.letter;
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: const Color(0xE632261C), behavior: SnackBarBehavior.floating));
  }

  Future<void> _toggleStar() async {
    HapticFeedback.selectionClick();
    final next = _letter.withExtraPatch({'is_starred': !_letter.isStarred});
    await LetterDb.updateLetterExtra(next);
    if (!mounted) return;
    setState(() {
      _letter = next;
      _dirty = true;
    });
    _toast(next.isStarred ? tr("已星标收藏这封信 ⭐") : tr("已取消星标"));
  }

  Future<void> _openAddReplySheet() async {
    final ctrl = TextEditingController();
    final content = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.paper,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tr("给过去的自己回一句"), style: TextStyle(fontFamily: kFontFamily, fontSize: 21, color: AppColors.ink)),
              const SizedBox(height: 4),
              Text(trp("写于 {0} 天后的时光批注，会贴在这封信的信尾", [diffDays(_letter.createdAt)]), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFDF8),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.line),
                ),
                child: TextField(
                  controller: ctrl,
                  autofocus: true,
                  maxLines: 4,
                  minLines: 2,
                  style: const TextStyle(fontFamily: kFontFamily, fontSize: 16.5, height: 1.65, color: AppColors.ink),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: tr("比如：现在的我告诉你，那件事后来真的顺利过去啦…"),
                    hintStyle: TextStyle(fontFamily: kFontFamily, fontSize: 14.5, color: Color(0xFFB7A794)),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                  ),
                  child: Text(tr("贴在信尾 ✉️"), style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        );
      },
    );
    ctrl.dispose();
    if (content == null || content.isEmpty || !mounted) return;
    HapticFeedback.lightImpact();
    final reply = LetterReply(
      id: 'r_${DateTime.now().millisecondsSinceEpoch}',
      createdAt: DateTime.now().millisecondsSinceEpoch,
      content: content,
    );
    final updatedReplies = [..._letter.replies, reply];
    final next = _letter.withExtraPatch({
      'replies': updatedReplies.map((r) => r.toJson()).toList(),
    });
    await LetterDb.updateLetterExtra(next);
    if (!mounted) return;
    setState(() {
      _letter = next;
      _dirty = true;
    });
    _toast(tr("时光回信已贴在信尾 ✉️"));
  }

  Future<void> _deleteReply(LetterReply target) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.paper,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(tr("删掉这条回信？"), style: TextStyle(fontFamily: kFontFamily, color: AppColors.ink)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr("留着"), style: TextStyle(color: AppColors.muted))),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent, foregroundColor: Colors.white),
            child: Text(tr("删除")),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final updatedReplies = _letter.replies.where((r) => r.id != target.id).toList();
    final next = _letter.withExtraPatch({
      'replies': updatedReplies.map((r) => r.toJson()).toList(),
    });
    await LetterDb.updateLetterExtra(next);
    if (!mounted) return;
    setState(() {
      _letter = next;
      _dirty = true;
    });
  }

  Future<void> _drawAgain() async {
    HapticFeedback.lightImpact();
    final res = await LetterDb.pickRandomLetter(excludeId: _letter.id);
    final next = res['letter'] as Letter?;
    final minDays = (res['minDays'] as int?) ?? 7;
    if (next == null) {
      _toast(tr("其他可拆的信已经都在这啦（或都被设为封存）"));
      return;
    }
    if (mounted) {
      setState(() => _letter = next);
      if (res['fallback'] == true) _toast(trp("满 {0} 天的信不多，先从这些可拆的信里抽", [minDays]));
    }
  }

  Future<void> _confirmDelete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.paper,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(tr("删掉这封信？"), style: TextStyle(fontFamily: kFontFamily, color: AppColors.ink)),
        content: Text(tr("删掉后就不能再打开了。如果里面有舍不得的话，建议先去邮箱备份一下。"), style: TextStyle(fontSize: 14, height: 1.6, color: Color(0xFF6F6051))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr("留着"), style: TextStyle(color: AppColors.muted))),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent, foregroundColor: Colors.white),
            child: Text(tr("确认删除")),
          ),
        ],
      ),
    );
    if (ok == true && !_deleting) {
      _deleting = true;
      await LetterDb.deleteLetter(_letter.id);
      if (mounted) Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tpl = tplById(_letter.tpl);
    int staggerIndex = 0;

    final contentWidgets = <Widget>[];

    // 1. 卡片信专属展示卡
    if (_letter.kind == 'card') {
      final c = Color((_letter.extra['card_color'] as int?) ?? 0xFFC9795B);
      final emoji = (_letter.extra['card_emoji'] as String?) ?? '🎴';
      final title = displayCardTitle(_letter.extra);
      final prompt = displayCardPrompt(_letter.extra);
      contentWidgets.add(StaggeredItem(
        key: ValueKey('${_letter.id}_$staggerIndex'),
        index: staggerIndex++,
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 20),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [c.withValues(alpha: 0.14), c.withValues(alpha: 0.28)]),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: c.withValues(alpha: 0.45)),
          ),
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 40)),
              const SizedBox(height: 8),
              Text(title, style: TextStyle(fontFamily: kFontFamily, fontSize: 22, fontWeight: FontWeight.w600, color: c)),
              const SizedBox(height: 10),
              Text(prompt, textAlign: TextAlign.center, style: const TextStyle(fontFamily: kFontFamily, fontSize: 16, height: 1.75, color: AppColors.ink)),
            ],
          ),
        ),
      ));
    }

    // 2. 奇怪的感觉标签云
    if (_letter.kind == 'mood_piece') {
      final tags = localizedStoredTags((_letter.extra['tags'] as List?)?.cast<String>() ?? const []);
      if (tags.isNotEmpty) {
        const tagColors = [Color(0xFFF7E6D2), Color(0xFFF7DFE0), Color(0xFFE6F0E4), Color(0xFFE5EAF5), Color(0xFFF3ECDA)];
        contentWidgets.add(StaggeredItem(
          key: ValueKey('${_letter.id}_$staggerIndex'),
          index: staggerIndex++,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr("那天的一种奇怪感觉，像——"), style: TextStyle(fontFamily: kFontFamily, fontSize: 14, color: AppColors.muted)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 9,
                  children: List.generate(tags.length, (i) {
                    return Transform.rotate(
                      angle: (i.isEven ? -0.03 : 0.03),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(color: tagColors[i % tagColors.length], borderRadius: BorderRadius.circular(18)),
                        child: Text(tags[i], style: const TextStyle(fontFamily: kFontFamily, fontSize: 16.5, color: Color(0xFF4D3E30))),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ));
      }
    }

    // 3. 普通文字与图片块
    for (final b in _letter.blocks) {
      if (b.type == 'text') {
        contentWidgets.add(StaggeredItem(
          key: ValueKey('${_letter.id}_$staggerIndex'),
          index: staggerIndex++,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(b.content, style: const TextStyle(fontFamily: kFontFamily, fontSize: 19, height: 1.9, color: AppColors.ink)),
          ),
        ));
      } else {
        final imgPath = LetterDb.imageFilePath(b.content);
        contentWidgets.add(StaggeredItem(
          key: ValueKey('${_letter.id}_$staggerIndex'),
          index: staggerIndex++,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: GestureDetector(
              onTap: () => showImageLightbox(context, imgPath),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.file(
                  File(imgPath),
                  width: double.infinity,
                  fit: BoxFit.fitWidth,
                  errorBuilder: (_, __, ___) => Container(
                    height: 120,
                    alignment: Alignment.center,
                    color: const Color(0xFFF0E8DA),
                    child: Text(tr("图片文件未找到"), style: TextStyle(color: AppColors.muted)),
                  ),
                ),
              ),
            ),
          ),
        ));
      }
    }

    final replies = _letter.replies;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.pop(context, _dirty);
      },
      child: Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        foregroundColor: AppColors.ink,
        title: Text(widget.fromDraw ? tr("这封来自往日的信") : tr("往日来信"), style: const TextStyle(fontFamily: kFontFamily, fontSize: 18)),
        actions: [
          IconButton(
            tooltip: _letter.isStarred ? tr("取消星标") : tr("星标收藏"),
            onPressed: _toggleStar,
            icon: Icon(
              _letter.isStarred ? Icons.star_rounded : Icons.star_border_rounded,
              color: _letter.isStarred ? const Color(0xFFD49A3A) : AppColors.muted,
              size: 23,
            ),
          ),
          IconButton(tooltip: tr("删除这封信"), onPressed: _confirmDelete, icon: const Icon(Icons.delete_outline, color: AppColors.muted, size: 21)),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 34),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              decoration: BoxDecoration(color: const Color(0xFFF5E9D7), borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFE6D4B8)),
              ),
              child: Text(eraPhrase(_letter.createdAt), style: const TextStyle(fontFamily: kFontFamily, fontSize: 15, color: Color(0xFF8D5C3C))),
            ),
            const SizedBox(height: 14),
            Hero(
              tag: widget.fromDraw ? 'draw_${_letter.id}' : 'env_${_letter.id}',
              child: Material(
                color: Colors.transparent,
                child: PaperContainer(
                  tpl: tpl,
                  blocksForDupCheck: _letter.blocks,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${fmtDate(_letter.createdAt)} · ${fmtTime(_letter.createdAt)}', style: const TextStyle(fontFamily: kFontFamily, fontSize: 14.5, color: Color(0xFF6E5C4B))),
                          Text('${_letter.moodIcon} ${moodLabel(_letter.moodIcon, _letter.moodText)}', style: const TextStyle(fontSize: 12, color: AppColors.accent)),
                        ],
                      ),
                      const SizedBox(height: 14),
                      ...contentWidgets,
                      const SizedBox(height: 14),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          _letter.kind == 'card' ? tr("—— 来自那天的一次抽卡") : tr("—— 过去的你 敬上"),
                          style: const TextStyle(fontFamily: kFontFamily, color: Color(0xFF8D7966), fontSize: 14.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // 时光回信区（来自未来的批注）
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFAF3E6),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE5D8C3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        replies.isEmpty ? tr("时光回信") : trp("时光回信（{0}）", [replies.length]),
                        style: const TextStyle(fontFamily: kFontFamily, fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.ink),
                      ),
                      TextButton.icon(
                        onPressed: _openAddReplySheet,
                        icon: const Icon(Icons.edit_note, size: 17, color: AppColors.accent),
                        label: Text(tr("给过去的自己回一句"), style: TextStyle(fontSize: 12.5, color: AppColors.accent)),
                        style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4)),
                      ),
                    ],
                  ),
                  if (replies.isEmpty)
                    Text(
                      tr("重读这封信时如果有新感触，可以在信尾留一句给过去自己的回信。"),
                      style: TextStyle(fontSize: 12.5, color: AppColors.muted, height: 1.5),
                    )
                  else
                    ...replies.map((r) {
                      final gapDays = ((r.createdAt - _letter.createdAt) / 86400000).floor();
                      final gapLabel = gapDays <= 0 ? tr("当天回信") : trp("{0} 天后的回信", [gapDays]);
                      return Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(top: 10),
                        padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFDF8),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFE9DEC9)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('${fmtDate(r.createdAt)} · $gapLabel', style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                                GestureDetector(
                                  onTap: () => _deleteReply(r),
                                  child: const Icon(Icons.close, size: 14, color: Color(0xFFC2B29F)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Text(r.content, style: const TextStyle(fontFamily: kFontFamily, fontSize: 15.5, height: 1.65, color: AppColors.ink)),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context, _dirty);
                      widget.onGoBox?.call();
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.line),
                      backgroundColor: const Color(0xFFFFFDF8),
                      foregroundColor: const Color(0xFF7B6855),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    ),
                    child: Text(widget.fromDraw ? tr("去邮箱看看") : tr("返回邮箱"), style: const TextStyle(fontSize: 14)),
                  ),
                ),
                if (widget.fromDraw) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _drawAgain,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: Colors.white,
                        elevation: 2,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      ),
                      child: Text(tr("再拆一封 🎲"), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
      ),
    );
  }
}
