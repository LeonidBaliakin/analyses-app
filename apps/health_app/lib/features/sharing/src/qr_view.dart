import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr/qr.dart';

class DemoShareQr extends StatelessWidget {
  const DemoShareQr({
    required this.link,
    required this.label,
    this.size = 144,
    super.key,
  });
  final String link, label;
  final double size;
  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    image: true,
    child: SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        key: ValueKey(link),
        painter: _QrPainter(
          QrImage(
            QrCode.fromData(
              data: link,
              errorCorrectLevel: QrErrorCorrectLevel.M,
            ),
          ),
        ),
      ),
    ),
  );
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.qr);
  final QrImage qr;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = OrangePalette.onBrand);
    final scale = size.width / (qr.moduleCount + 8),
        paint = Paint()
          ..color = OrangePalette.qrInk
          ..isAntiAlias = false;
    for (var r = 0; r < qr.moduleCount; r++) {
      for (var c = 0; c < qr.moduleCount; c++) {
        if (qr.isDark(r, c)) {
          canvas.drawRect(
            Rect.fromLTWH((c + 4) * scale, (r + 4) * scale, scale, scale),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.qr != qr;
}
