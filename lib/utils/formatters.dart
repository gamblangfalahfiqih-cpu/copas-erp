import 'package:flutter/material.dart';

class CopasColors {
  static const Color bg50 = Color(0xFFFDF8F6);
  static const Color bg100 = Color(0xFFFBE8E6);
  static const Color amber500 = Color(0xFFD97706);
  static const Color amber600 = Color(0xFFB45309);
  static const Color amber700 = Color(0xFF92400E);
  static const Color brown850 = Color(0xFF78350F);
  static const Color brown900 = Color(0xFF451A03);
  static const Color emerald = Color(0xFF059669);
  static const Color danger = Color(0xFFDC2626);
  static const Color surface = Color(0xFFF9FAFB);
}

String formatRupiah(int amount) {
  final isNegative = amount < 0;
  final digits = amount.abs().toString();
  final buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    final posFromEnd = digits.length - i;
    buffer.write(digits[i]);
    if (posFromEnd > 1 && posFromEnd % 3 == 1) {
      buffer.write('.');
    }
  }
  return '${isNegative ? '-' : ''}Rp ${buffer.toString()}';
}

String formatDateKey(DateTime dt) {
  final y = dt.year.toString().padLeft(4, '0');
  final m = dt.month.toString().padLeft(2, '0');
  final d = dt.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

String formatTimeWib(DateTime dt) {
  final h = dt.hour.toString().padLeft(2, '0');
  final m = dt.minute.toString().padLeft(2, '0');
  return '$h:$m WIB';
}

String formatDateTimeId(DateTime dt) =>
    '${formatDateKey(dt)} ${formatTimeWib(dt)}';

void showAppToast(
  BuildContext context,
  String message, {
  bool isError = false,
  bool isInfo = false,
}) {
  final color = isError
      ? CopasColors.danger
      : isInfo
          ? CopasColors.amber500
          : CopasColors.emerald;
  final icon = isError
      ? Icons.warning_amber_rounded
      : isInfo
          ? Icons.info_outline
          : Icons.check_circle_outline;

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: color,
        duration: const Duration(seconds: 3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
}