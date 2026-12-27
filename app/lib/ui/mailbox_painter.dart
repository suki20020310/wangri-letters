import 'package:letters_app/l10n/strings.dart';
import 'package:flutter/material.dart';

import 'theme.dart';

class MailboxSkin {
  final String id;
  final String name;
  final String desc;
  final IconData icon;
  final Color mainColor;
  final Color trayColor;

  String get displayName => tr(name);
  String get displayDesc => tr(desc);

  const MailboxSkin({
    required this.id,
    required this.name,
    required this.desc,
    required this.icon,
    required this.mainColor,
    required this.trayColor,
  });
}

List<MailboxSkin> kMailboxSkins = [
  MailboxSkin(
    id: 'red_postbox',
    name: tr("复古红邮筒"),
    desc: tr("经典圆顶红邮筒，盖上火漆投进去，像寄往一个很远的年代"),
    icon: Icons.local_post_office,
    mainColor: Color(0xFFB84435),
    trayColor: Color(0xFFF1E6D5),
  ),
  MailboxSkin(
    id: 'wood_cream',
    name: tr("奶油白橡木信箱"),
    desc: tr("挂在窗台下的小木屋信箱，阳光晒过木头暖暖的"),
    icon: Icons.home_outlined,
    mainColor: Color(0xFFE8D8BE),
    trayColor: Color(0xFFEFE4D0),
  ),
  MailboxSkin(
    id: 'forest_green',
    name: tr("森系绿铁皮邮筒"),
    desc: tr("邮差绿铁箱配黄铜小锁扣，安安静静替你守住心事"),
    icon: Icons.lock_outline,
    mainColor: Color(0xFF3E6B56),
    trayColor: Color(0xFFE7EBE2),
  ),
  MailboxSkin(
    id: 'sakura_pink',
    name: tr("樱花粉铁艺邮箱"),
    desc: tr("淡粉金属小邮箱，连等待回信都变得软乎乎的"),
    icon: Icons.favorite_border,
    mainColor: Color(0xFFE9A8B4),
    trayColor: Color(0xFFF7ECEC),
  ),
];

MailboxSkin skinById(String id) {
  return kMailboxSkins.firstWhere((s) => s.id == id, orElse: () => kMailboxSkins.first);
}

/// 矢量绘制的邮箱外观（4 款不同造型）
class MailboxArt extends StatelessWidget {
  final String skinId;
  final double width;
  final double height;

  const MailboxArt({super.key, required this.skinId, this.width = 190, this.height = 165});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(painter: _MailboxPainter(skinId)),
    );
  }
}

class _MailboxPainter extends CustomPainter {
  final String skinId;
  _MailboxPainter(this.skinId);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    // 地面柔和阴影
    final shadowPaint = Paint()..color = const Color(0x22000000);
    canvas.drawOval(Rect.fromCenter(center: Offset(cx, h - 5), width: w * 0.78, height: 14), shadowPaint);

    switch (skinId) {
      case 'wood_cream':
        _drawWoodBox(canvas, w, h, cx);
        break;
      case 'forest_green':
        _drawGreenBox(canvas, w, h, cx);
        break;
      case 'sakura_pink':
        _drawPinkBox(canvas, w, h, cx);
        break;
      case 'red_postbox':
      default:
        _drawRedPostbox(canvas, w, h, cx);
    }
  }

  void _drawRedPostbox(Canvas canvas, double w, double h, double cx) {
    final bodyW = w * 0.52;
    final left = cx - bodyW / 2;
    final top = h * 0.14;
    final bottom = h - 22;

    // 底座
    final basePaint = Paint()..color = const Color(0xFF8E2D24);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(left - 10, bottom - 8, bodyW + 20, 20), const Radius.circular(5)), basePaint);
    // 桶身渐变
    final bodyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [const Color(0xFFCE5040), const Color(0xFFB03A2D), const Color(0xFF8F2C21)],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Rect.fromLTWH(left, top, bodyW, bottom - top));
    canvas.drawRRect(RRect.fromRectAndCorners(Rect.fromLTWH(left, top, bodyW, bottom - top), topLeft: Radius.circular(bodyW / 2), topRight: Radius.circular(bodyW / 2)), bodyPaint);

    // 顶盖金属边环
    final rimPaint = Paint()..color = const Color(0xFF7E241C);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(left - 5, h * 0.38, bodyW + 10, 9), const Radius.circular(4)), rimPaint);

    // 投递口黑色横槽
    final slotPaint = Paint()..color = const Color(0xFF2A1A18);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, h * 0.46), width: bodyW * 0.66, height: 12), const Radius.circular(4)), slotPaint);
    // 投递口下沿高光
    canvas.drawLine(Offset(cx - bodyW * 0.3, h * 0.46 + 8), Offset(cx + bodyW * 0.3, h * 0.46 + 8), Paint()..color = const Color(0x66FFFFFF)..strokeWidth = 1.5);

    // 白色铭牌框
    final platePaint = Paint()..color = const Color(0xFFF7EEDB);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, h * 0.66), width: bodyW * 0.56, height: h * 0.17), const Radius.circular(5)), platePaint);
    _text(canvas, Offset(cx, h * 0.66 - 2), tr("往日来信"), 11, const Color(0xFF9B372B), bold: true);
    _text(canvas, Offset(cx, h * 0.66 + 10), 'POST', 8.5, const Color(0xFF9B372B));

    // 门把圆钮
    canvas.drawCircle(Offset(cx, h * 0.84), 4, Paint()..color = const Color(0xFFD9B26A));
  }

  void _drawWoodBox(Canvas canvas, double w, double h, double cx) {
    final boxW = w * 0.58;
    final left = cx - boxW / 2;
    final bodyTop = h * 0.36;
    final bottom = h - 20;

    // 两侧小木腿
    final legPaint = Paint()..color = const Color(0xFF9E7853);
    canvas.drawRect(Rect.fromLTWH(left + 10, bottom - 2, 9, 18), legPaint);
    canvas.drawRect(Rect.fromLTWH(left + boxW - 19, bottom - 2, 9, 18), legPaint);

    // 斜顶屋顶
    final roofPath = Path()
      ..moveTo(left - 14, bodyTop + 4)
      ..lineTo(cx, h * 0.10)
      ..lineTo(left + boxW + 14, bodyTop + 4)
      ..close();
    canvas.drawPath(roofPath, Paint()..color = const Color(0xFFA9825D));
    final roofInner = Path()
      ..moveTo(left - 6, bodyTop)
      ..lineTo(cx, h * 0.14)
      ..lineTo(left + boxW + 6, bodyTop)
      ..close();
    canvas.drawPath(roofInner, Paint()..color = const Color(0xFFC7A47D));

    // 木箱身渐变
    final bodyPaint = Paint()
      ..shader = LinearGradient(
        colors: [const Color(0xFFF5EBDA), const Color(0xFFE6D3B5)],
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(left, bodyTop, boxW, bottom - bodyTop));
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(left, bodyTop, boxW, bottom - bodyTop), const Radius.circular(4)), bodyPaint);

    // 木纹竖线
    final grainPaint = Paint()..color = const Color(0x226F5033)..strokeWidth = 1;
    for (int i = 1; i <= 4; i++) {
      final gx = left + boxW * i / 5;
      canvas.drawLine(Offset(gx, bodyTop + 4), Offset(gx, bottom - 4), grainPaint);
    }

    // 投递口深木槽
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, bodyTop + 22), width: boxW * 0.7, height: 9), const Radius.circular(3)), Paint()..color = const Color(0xFF5D432E));

    // 小挂牌
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, bodyTop + 56), width: 44, height: 30), const Radius.circular(6)), Paint()..color = const Color(0xFF8B6545));
    _text(canvas, Offset(cx, bodyTop + 56), tr("信"), 16, const Color(0xFFF7EEDB));
  }

  void _drawGreenBox(Canvas canvas, double w, double h, double cx) {
    final bodyW = w * 0.54;
    final left = cx - bodyW / 2;
    final top = h * 0.2;
    final bottom = h - 20;

    // 底部支脚
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(left - 6, bottom - 6, bodyW + 12, 18), const Radius.circular(5)), Paint()..color = const Color(0xFF284A3A));

    final bodyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft, end: Alignment.centerRight,
        colors: [const Color(0xFF4F856C), const Color(0xFF3E6B56), const Color(0xFF2D503E)],
      ).createShader(Rect.fromLTWH(left, top, bodyW, bottom - top));
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(left, top, bodyW, bottom - top), const Radius.circular(12)), bodyPaint);

    // 顶檐
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, top + 4), width: bodyW + 14, height: 12), const Radius.circular(6)), Paint()..color = const Color(0xFF315845));

    // 竖向加强筋
    final ribPaint = Paint()..color = const Color(0x26333333)..strokeWidth = 3;
    canvas.drawLine(Offset(left + 12, top + 20), Offset(left + 12, bottom - 10), ribPaint);
    canvas.drawLine(Offset(left + bodyW - 12, top + 20), Offset(left + bodyW - 12, bottom - 10), ribPaint);

    // 投递口
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, h * 0.43), width: bodyW * 0.62, height: 10), const Radius.circular(4)), Paint()..color = const Color(0xFF162B21));

    // 黄铜锁扣与铭牌
    final brass = Paint()..color = const Color(0xFFD9B26A);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, h * 0.62), width: 28, height: 30), const Radius.circular(5)), brass);
    canvas.drawCircle(Offset(cx, h * 0.615), 3, Paint()..color = const Color(0xFF5D4420));
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, h * 0.78), width: bodyW * 0.52, height: 20), const Radius.circular(4)), brass);
    _text(canvas, Offset(cx, h * 0.78), tr("铁皮信箱"), 10, const Color(0xFF2D503E), bold: true);
  }

  void _drawPinkBox(Canvas canvas, double w, double h, double cx) {
    final bodyW = w * 0.56;
    final left = cx - bodyW / 2;
    final top = h * 0.17;
    final bottom = h - 22;

    // 小圆脚
    canvas.drawCircle(Offset(left + 14, bottom + 6), 8, Paint()..color = const Color(0xFFC98291));
    canvas.drawCircle(Offset(left + bodyW - 14, bottom + 6), 8, Paint()..color = const Color(0xFFC98291));

    final bodyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [const Color(0xFFF5C2CC), const Color(0xFFE7A2AF), const Color(0xFFD68E9B)],
      ).createShader(Rect.fromLTWH(left, top, bodyW, bottom - top));
    canvas.drawRRect(
      RRect.fromRectAndCorners(Rect.fromLTWH(left, top, bodyW, bottom - top), topLeft: Radius.circular(bodyW * 0.45), topRight: Radius.circular(bodyW * 0.45), bottomLeft: const Radius.circular(14), bottomRight: const Radius.circular(14)),
      bodyPaint,
    );

    // 顶部小爱心徽标
    _drawHeart(canvas, Offset(cx, h * 0.29), 9, const Color(0xFFFFF4F6));

    // 投递口
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, h * 0.44), width: bodyW * 0.64, height: 10), const Radius.circular(5)), Paint()..color = const Color(0xFF8B4C58));

    // 奶白铭牌
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, h * 0.65), width: bodyW * 0.62, height: 30), const Radius.circular(15)), Paint()..color = const Color(0xFFFFF6F8));
    _text(canvas, Offset(cx, h * 0.65), 'for you ♡', 12, const Color(0xFFC46F82), bold: true);

    // 小装饰圆点
    final dotPaint = Paint()..color = const Color(0x55FFFFFF);
    canvas.drawCircle(Offset(left + 14, h * 0.55), 3.5, dotPaint);
    canvas.drawCircle(Offset(left + bodyW - 15, h * 0.56), 3, dotPaint);
  }

  void _drawHeart(Canvas canvas, Offset c, double r, Color color) {
    final paint = Paint()..color = color;
    final path = Path();
    path.moveTo(c.dx, c.dy + r * 0.8);
    path.cubicTo(c.dx - r * 1.5, c.dy - r * 0.2, c.dx - r * 0.7, c.dy - r * 1.3, c.dx, c.dy - r * 0.4);
    path.cubicTo(c.dx + r * 0.7, c.dy - r * 1.3, c.dx + r * 1.5, c.dy - r * 0.2, c.dx, c.dy + r * 0.8);
    canvas.drawPath(path, paint);
  }

  void _text(Canvas canvas, Offset center, String text, double size, Color color, {bool bold = false}) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: TextStyle(fontFamily: kFontFamily, fontSize: size, color: color, fontWeight: bold ? FontWeight.w600 : FontWeight.normal)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => oldDelegate is! _MailboxPainter || oldDelegate.skinId != skinId;
}

/// 旋转邮戳小组件（邮箱页可复用）
class SmallPostmark extends StatelessWidget {
  final DateTime date;
  const SmallPostmark({super.key, required this.date});

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.2,
      child: Container(
        width: 52, height: 52,
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0x66A45240), width: 1.3)),
        child: Center(
          child: Container(
            width: 43, height: 43,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0x44A45240))),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('${date.month}.${date.day}', style: const TextStyle(fontSize: 11, color: Color(0xB8A45240), fontFamily: kFontFamily, height: 1.1)),
                Text('${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}', style: const TextStyle(fontSize: 8.5, color: Color(0x99A45240), height: 1.1)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
