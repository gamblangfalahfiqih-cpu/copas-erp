import 'dart:math';
import 'package:flutter/material.dart';
import '../utils/formatters.dart';

class WeeklySalesChart extends StatelessWidget {
  final List<int> dailyTotals; // 7 angka: Senin..Minggu

  const WeeklySalesChart({super.key, required this.dailyTotals});

  static const _labels = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

  @override
  Widget build(BuildContext context) {
    final maxVal = dailyTotals.fold<int>(0, max);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 190,
          width: double.infinity,
          child: CustomPaint(
            painter: _LineChartPainter(dailyTotals),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(7, (i) {
            return Column(
              children: [
                Text(
                  _labels[i],
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade600,
                  ),
                ),
                Text(
                  dailyTotals[i] > 0
                      ? '${(dailyTotals[i] / 1000).round()}k'
                      : '0',
                  style: const TextStyle(
                    fontSize: 10,
                    color: CopasColors.amber700,
                  ),
                ),
              ],
            );
          }),
        ),
        if (maxVal == 0)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              'Belum ada transaksi lunas minggu ini. Grafik akan terisi otomatis setelah pembayaran selesai.',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
            ),
          ),
      ],
    );
  }
}

class _LineChartPainter extends CustomPainter {
  final List<int> values;

  _LineChartPainter(this.values);

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFFE5E7EB)
      ..strokeWidth = 1;

    const topPad = 14.0;
    const bottomPad = 10.0;
    const sidePad = 12.0;
    final usableH = size.height - topPad - bottomPad;
    final usableW = size.width - sidePad * 2;

    for (int i = 0; i <= 3; i++) {
      final y = topPad + (usableH * i / 3);
      canvas.drawLine(
        Offset(sidePad, y),
        Offset(size.width - sidePad, y),
        gridPaint,
      );
    }

    if (values.isEmpty) return;
    final maxVal = max(1, values.fold<int>(0, max));

    final points = <Offset>[];
    for (int i = 0; i < values.length; i++) {
      final x = sidePad + (usableW * i / max(1, values.length - 1));
      final ratio = values[i] / maxVal;
      final y = topPad + usableH - (usableH * ratio);
      points.add(Offset(x, y));
    }

    final fillPath = Path()..moveTo(points.first.dx, topPad + usableH);
    for (final p in points) {
      fillPath.lineTo(p.dx, p.dy);
    }
    fillPath
      ..lineTo(points.last.dx, topPad + usableH)
      ..close();

    final fillPaint = Paint()
      ..color = const Color.fromRGBO(217, 119, 6, 0.12)
      ..style = PaintingStyle.fill;
    canvas.drawPath(fillPath, fillPaint);

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      linePath.lineTo(points[i].dx, points[i].dy);
    }
    final linePaint = Paint()
      ..color = CopasColors.amber500
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(linePath, linePaint);

    final dotPaint = Paint()..color = CopasColors.amber600;
    final innerPaint = Paint()..color = Colors.white;
    for (final p in points) {
      canvas.drawCircle(p, 5, dotPaint);
      canvas.drawCircle(p, 2.2, innerPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) => true;
}