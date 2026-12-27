import 'package:letters_app/l10n/strings.dart';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/cards_pool.dart';
import 'letter_widgets.dart';
import 'theme.dart';

/// 播放「折信 → 装封盖火漆 → 飞进邮筒」的寄信仪式动画，结束后自动关闭
Future<void> showSendRitual(BuildContext context, {required Color paperColor, String cardTitle = ''}) {
  return Navigator.push(
    context,
    PageRouteBuilder(
      opaque: false,
      barrierColor: const Color(0x8C2B2118),
      barrierDismissible: false,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
      pageBuilder: (ctx, _, __) => _SendRitualPage(paperColor: paperColor, cardTitle: cardTitle),
    ),
  );
}

class _SendRitualPage extends StatefulWidget {
  final Color paperColor;
  final String cardTitle;
  const _SendRitualPage({required this.paperColor, required this.cardTitle});

  @override
  State<_SendRitualPage> createState() => _SendRitualPageState();
}

class _SendRitualPageState extends State<_SendRitualPage> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final String _whisper;
  bool _closed = false;
  bool _hapticFired = false;

  @override
  void initState() {
    super.initState();
    _whisper = kSendWhispers[Random().nextInt(kSendWhispers.length)];
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2100));
    _ctrl.addListener(() {
      if (!_hapticFired && _ctrl.value >= 0.48) {
        _hapticFired = true;
        HapticFeedback.mediumImpact();
      }
    });
    _ctrl.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_closed && mounted) {
        _closed = true;
        Navigator.pop(context);
      }
    });
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Center(
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (context, _) {
            final t = _ctrl.value;
            // 阶段 1：0~0.30 信纸折叠收拢
            final fold = Curves.easeInOut.transform((t / 0.3).clamp(0.0, 1.0));
            // 阶段 2：信封出现 0.22~0.42；火漆盖下 0.36~0.52
            final envAppear = Curves.easeOut.transform(((t - 0.22) / 0.2).clamp(0.0, 1.0));
            final sealScale = t < 0.36
                ? 2.2
                : 2.2 - 1.2 * Curves.easeInBack.transform(((t - 0.36) / 0.16).clamp(0.0, 1.0));
            final sealOpacity = ((t - 0.34) / 0.08).clamp(0.0, 1.0);
            // 波纹扩散 0.48~0.68
            final rippleT = ((t - 0.48) / 0.2).clamp(0.0, 1.0);
            // 阶段 3：0.66~1.0 落入底部中央的邮箱
            final flyT = Curves.easeInCubic.transform(((t - 0.66) / 0.34).clamp(0.0, 1.0));

            final offset = Offset(0, 340 * flyT);
            final wholeScale = (1 - 0.72 * flyT).clamp(0.05, 1.0);
            final wholeOpacity = (1 - flyT * 1.35).clamp(0.0, 1.0);

            String stageText = '正在把信纸折好…';
            if (t >= 0.33 && t < 0.66) stageText = '盖上专属火漆印';
            if (t >= 0.66) stageText = _whisper;

            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Opacity(
                  opacity: wholeOpacity,
                  child: Transform.translate(
                    offset: offset,
                    child: Transform.scale(
                      scale: wholeScale,
                      child: SizedBox(
                        width: 240,
                        height: 270,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // 折起的信纸
                            if (envAppear < 0.95)
                              Opacity(
                                opacity: (1 - envAppear).clamp(0.0, 1.0),
                                child: Transform(
                                  alignment: Alignment.center,
                                  transform: Matrix4.identity()..scale(1 - 0.12 * fold, 1 - 0.46 * fold),
                                  child: Container(
                                    width: 226,
                                    height: 264,
                                    decoration: BoxDecoration(
                                      color: widget.paperColor,
                                      borderRadius: BorderRadius.circular(10),
                                      boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 20, offset: Offset(0, 8))],
                                    ),
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(widget.cardTitle.isEmpty ? tr("往日来信") : widget.cardTitle, style: const TextStyle(fontFamily: kFontFamily, fontSize: 18, color: AppColors.ink)),
                                        const SizedBox(height: 14),
                                        ...List.generate(5, (_) => Container(margin: const EdgeInsets.only(bottom: 12), height: 3, width: 140, color: const Color(0x224A3A2A))),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            // 合拢后的信封
                            Opacity(
                              opacity: envAppear.clamp(0.0, 1.0),
                              child: Transform.scale(
                                scale: 0.86 + 0.14 * envAppear,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Container(
                                      width: 236,
                                      height: 158,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF3EADB),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(color: const Color(0xFFD8C8B2)),
                                        boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 26, offset: Offset(0, 12))],
                                      ),
                                    ),
                                    // 顶部封口三角
                                    Positioned(
                                      top: 0, left: 0,
                                      child: ClipPath(
                                        clipper: TriangleClipper(),
                                        child: Container(width: 236, height: 82, color: const Color(0xFFE6D9C4)),
                                      ),
                                    ),
                                    // 信封底部小字
                                    Positioned(
                                      bottom: 12, left: 18,
                                      child: Text(tr("To：未来的我"), style: TextStyle(fontFamily: kFontFamily, fontSize: 12, color: Color(0xFF8C7862))),
                                    ),
                                    // 火漆扩散光圈
                                    if (rippleT > 0 && rippleT < 1)
                                      Container(
                                        width: 72 + 90 * rippleT,
                                        height: 72 + 90 * rippleT,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(color: AppColors.wax1.withValues(alpha: 0.5 * (1 - rippleT)), width: 2),
                                        ),
                                      ),
                                    // 火漆章本体
                                    Opacity(
                                      opacity: sealOpacity,
                                      child: Transform.scale(
                                        scale: sealScale.clamp(0.7, 2.2),
                                        child: const WaxSeal(size: 66),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  stageText,
                  style: const TextStyle(fontFamily: kFontFamily, fontSize: 19, color: Color(0xFFF9EFE2), letterSpacing: 2),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
