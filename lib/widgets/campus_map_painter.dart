import 'package:flutter/material.dart';
import '../models/building.dart';

class CampusMapPainter extends CustomPainter {
  CampusMapPainter({required this.buildings, this.selectedId});
  final List<CampusBuilding> buildings;
  final String? selectedId;

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = const Color(0xFFF3F7F2);
    canvas.drawRect(Offset.zero & size, bg);

    // Soft green landscape zones.
    final green = Paint()..color = const Color(0xFFE4EEDF);
    canvas.drawRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * .03, size.height * .08, size.width * .28, size.height * .28),
      const Radius.circular(26)), green);
    canvas.drawRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * .60, size.height * .55, size.width * .34, size.height * .32),
      const Radius.circular(26)), green);

    // Walkways/roads.
    final road = Paint()..color = const Color(0xFFFFFFFF)..strokeWidth = 18..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(size.width * .02, size.height * .76), Offset(size.width * .98, size.height * .35), road);
    canvas.drawLine(Offset(size.width * .17, size.height * .02), Offset(size.width * .78, size.height * .98), road);
    final roadEdge = Paint()..color = const Color(0xFFE3E7E1)..strokeWidth = 1.2;
    canvas.drawLine(Offset(size.width * .02, size.height * .76), Offset(size.width * .98, size.height * .35), roadEdge);
    canvas.drawLine(Offset(size.width * .17, size.height * .02), Offset(size.width * .78, size.height * .98), roadEdge);

    // Trees as decorative map markers.
    final tree = Paint()..color = const Color(0xFFB6D2AE);
    for (final p in [
      Offset(size.width*.10,size.height*.20), Offset(size.width*.14,size.height*.23),
      Offset(size.width*.86,size.height*.18), Offset(size.width*.91,size.height*.22),
      Offset(size.width*.78,size.height*.78), Offset(size.width*.83,size.height*.82),
      Offset(size.width*.12,size.height*.87), Offset(size.width*.16,size.height*.83),
    ]) {
      canvas.drawCircle(p, 7, tree);
    }

    for (final b in buildings) {
      final center = Offset(b.mapX.clamp(.08, .92) * size.width, b.mapY.clamp(.08, .92) * size.height);
      final isSelected = b.id == selectedId;
      final w = size.width * .19;
      final h = size.height * .105;
      final top = Path()
        ..moveTo(center.dx, center.dy - h * .58)
        ..lineTo(center.dx + w * .52, center.dy - h * .25)
        ..lineTo(center.dx, center.dy + h * .08)
        ..lineTo(center.dx - w * .52, center.dy - h * .25)
        ..close();
      final left = Path()
        ..moveTo(center.dx - w * .52, center.dy - h * .25)
        ..lineTo(center.dx, center.dy + h * .08)
        ..lineTo(center.dx, center.dy + h * .68)
        ..lineTo(center.dx - w * .52, center.dy + h * .34)
        ..close();
      final right = Path()
        ..moveTo(center.dx, center.dy + h * .08)
        ..lineTo(center.dx + w * .52, center.dy - h * .25)
        ..lineTo(center.dx + w * .52, center.dy + h * .34)
        ..lineTo(center.dx, center.dy + h * .68)
        ..close();

      canvas.drawPath(left, Paint()..color = isSelected ? const Color(0xFF8BB3FF) : const Color(0xFFCFD9E8));
      canvas.drawPath(right, Paint()..color = isSelected ? const Color(0xFF477DE0) : const Color(0xFF9EACC2));
      canvas.drawPath(top, Paint()..color = isSelected ? const Color(0xFFBBD0FF) : const Color(0xFFE8EEF7));
      final outline = Paint()
        ..color = isSelected ? const Color(0xFF2563EB) : const Color(0xFF8392A8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isSelected ? 2.5 : 1;
      canvas.drawPath(top, outline);
      canvas.drawPath(left, outline);
      canvas.drawPath(right, outline);

      final label = TextPainter(
        text: TextSpan(text: b.blockNumber.isEmpty ? b.name : b.blockNumber,
          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700,
            color: isSelected ? const Color(0xFF1745A5) : const Color(0xFF283448))),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: size.width * .24);
      label.paint(canvas, Offset(center.dx - label.width / 2, center.dy + h * .72));
    }
  }

  @override
  bool shouldRepaint(covariant CampusMapPainter oldDelegate) =>
    oldDelegate.buildings != buildings || oldDelegate.selectedId != selectedId;
}
