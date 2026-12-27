import 'package:letters_app/l10n/strings.dart';
import 'dart:io';

import 'package:flutter/material.dart';

import '../models/letter.dart';
import 'theme.dart';

class TriangleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

/// 画信纸极淡横线的背景 painter
class PaperLinesPainter extends CustomPainter {
  final Color lineColor;
  PaperLinesPainter(this.lineColor);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 0.7;
    double y = 60;
    while (y < size.height) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      y += 36;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 火漆印章圆钮
class WaxSeal extends StatelessWidget {
  final VoidCallback? onTap;
  final double size;
  final String text;
  const WaxSeal({super.key, this.onTap, this.size = 74, this.text = '往'});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const RadialGradient(
            center: Alignment(-0.35, -0.4),
            radius: 0.95,
            colors: [AppColors.wax1, AppColors.wax2],
          ),
          boxShadow: const [
            BoxShadow(color: Color(0x598F2D22), blurRadius: 14, offset: Offset(0, 6)),
          ],
        ),
        child: Center(
          child: Container(
            width: size - 10,
            height: size - 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0x33FFFFFF), width: 1.2),
            ),
            alignment: Alignment.center,
            child: Text(
              text,
              style: TextStyle(
                fontFamily: kFontFamily,
                fontSize: size * 0.4,
                color: const Color(0xFFF7DFD6),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 信纸容器（支持纯色横线、明信片头图、整张图白纱底纹；自动去重头图）
class PaperContainer extends StatelessWidget {
  final LetterTemplate tpl;
  final Widget child;
  final List<LetterBlock>? blocksForDupCheck;

  const PaperContainer({
    super.key,
    required this.tpl,
    required this.child,
    this.blocksForDupCheck,
  });

  bool get _dupHead {
    final head = tpl.headAsset;
    if (head == null || blocksForDupCheck == null) return false;
    final core = head.split('/').last; // paper_snow.jpg
    for (final b in blocksForDupCheck!) {
      if (b.type == 'image' && b.content.contains(core)) return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x40BEAA8C)),
        boxShadow: const [
          BoxShadow(color: Color(0x17624A2D), blurRadius: 24, offset: Offset(0, 8)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          if (tpl.bgAsset != null) ...[
            Positioned.fill(child: Image.asset(tpl.bgAsset!, fit: BoxFit.cover)),
            const Positioned.fill(child: ColoredBox(color: Color(0xDEFCF9F2))),
          ] else
            Positioned.fill(
              child: ColoredBox(
                color: tpl.paperColor,
                child: CustomPaint(painter: PaperLinesPainter(const Color(0x16A58C6E))),
              ),
            ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, tpl.headAsset != null ? 14 : 20, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (tpl.headAsset != null && !_dupHead) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      tpl.headAsset!,
                      height: 200,
                      fit: BoxFit.cover,
                      alignment: const Alignment(0, -0.35),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                child,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 全屏可缩放图片预览（Lightbox）
Future<void> showImageLightbox(BuildContext context, String imagePath) {
  return Navigator.push(
    context,
    PageRouteBuilder(
      opaque: false,
      barrierColor: const Color(0xE816110D),
      barrierDismissible: true,
      pageBuilder: (ctx, _, __) => Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(ctx),
              child: SizedBox.expand(
                child: InteractiveViewer(
                  minScale: 0.8,
                  maxScale: 4.0,
                  child: Center(
                    child: Image.file(
                      File(imagePath),
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Text(
                        tr("图片文件未找到"),
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: GestureDetector(
                    onTap: () => Navigator.pop(ctx),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: const BoxDecoration(
                        color: Color(0x73000000),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close, color: Colors.white, size: 22),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
