import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/erp_models.dart';
import '../state/erp_store.dart';
import '../utils/excel_exporter.dart';
import '../utils/file_downloader.dart';
import '../utils/formatters.dart';

const _bulanPendek = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

const _bulanPanjang = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

/// Dipakai oleh role Kasir, Pelayan, dan Dapur untuk mencatat presensi pribadi.
class PresensiPage extends StatelessWidget {
  final ErpStore store;

  const PresensiPage({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final record = store.getTodayAttendance(
      employeeId: store.currentUserId,
      employeeName: store.currentUserName,
      role: store.currentRole?.employeeRoleName ?? '-',
    );

    final hasClockedIn = record.clockInTime != null;
    final hasClockedOut = record.clockOutTime != null;

    return Align(
      alignment: Alignment.topLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 580),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Presensi Karyawan',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Catat kehadiran masuk dan pulang shift Anda (${record.date}).',
              style: TextStyle(fontSize: 13.5, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${store.currentUserName} (${store.currentRole?.employeeRoleName ?? '-'})',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'STATUS KEHADIRAN',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                record.status,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: CopasColors.amber700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Durasi: ${record.durationText}',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Masuk: ${record.clockIn}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: CopasColors.emerald,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Pulang: ${record.clockOut}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: hasClockedIn
                              ? null
                              : () {
                                  final updated = store.clockInCurrentUser();
                                  if (updated == null) {
                                    showAppToast(
                                      context,
                                      'Anda sudah melakukan presensi masuk hari ini.',
                                      isError: true,
                                    );
                                    return;
                                  }
                                  showAppToast(
                                    context,
                                    'Presensi masuk tercatat pada ${updated.clockIn}',
                                  );
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: CopasColors.emerald,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: Colors.grey.shade200,
                            disabledForegroundColor: Colors.grey.shade600,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: Icon(
                            hasClockedIn ? Icons.check_circle : Icons.login,
                          ),
                          label: Text(
                            hasClockedIn
                                ? 'Sudah Presensi Masuk'
                                : 'Presensi Masuk',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: (!hasClockedIn || hasClockedOut)
                              ? null
                              : () {
                                  final updated = store.clockOutCurrentUser();
                                  if (updated == null) {
                                    showAppToast(
                                      context,
                                      !hasClockedIn
                                          ? 'Silakan lakukan presensi masuk terlebih dahulu.'
                                          : 'Anda sudah melakukan presensi pulang hari ini.',
                                      isError: true,
                                    );
                                    return;
                                  }
                                  showAppToast(
                                    context,
                                    'Presensi pulang tercatat pada ${updated.clockOut}',
                                    isInfo: true,
                                  );
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: CopasColors.danger,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: Colors.grey.shade200,
                            disabledForegroundColor: Colors.grey.shade600,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: Icon(
                            hasClockedOut ? Icons.check_circle : Icons.logout,
                          ),
                          label: Text(
                            hasClockedOut
                                ? 'Sudah Presensi Pulang'
                                : 'Presensi Pulang',
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (hasClockedIn || hasClockedOut) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: hasClockedOut
                            ? const Color(0xFFECFDF5)
                            : const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: hasClockedOut
                              ? const Color(0xFFA7F3D0)
                              : const Color(0xFFFDE68A),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 16,
                            color: hasClockedOut
                                ? CopasColors.emerald
                                : CopasColors.amber700,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              hasClockedOut
                                  ? 'Presensi shift hari ini sudah lengkap (Masuk: ${record.clockIn}, Pulang: ${record.clockOut}).'
                                  : 'Anda sudah presensi masuk pada ${record.clockIn}. Tekan Presensi Pulang saat shift berakhir.',
                              style: TextStyle(
                                fontSize: 12,
                                color: hasClockedOut
                                    ? CopasColors.emerald
                                    : CopasColors.amber700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dipakai oleh Admin untuk memantau presensi Harian & Laporan Mingguan/Bulanan/Tahunan.
class AdminPresensiMonitoringView extends StatefulWidget {
  final ErpStore store;

  const AdminPresensiMonitoringView({super.key, required this.store});

  @override
  State<AdminPresensiMonitoringView> createState() =>
      _AdminPresensiMonitoringViewState();
}

class _AdminPresensiMonitoringViewState
    extends State<AdminPresensiMonitoringView> {
  AttendancePeriod _period = AttendancePeriod.harian;
  DateTime _anchorDate = DateTime.now();
  String? _selectedEmployeeId; // null = semua karyawan

  ErpStore get store => widget.store;

  ({DateTime start, DateTime end}) _currentRange() {
    final a = _anchorDate;
    switch (_period) {
      case AttendancePeriod.harian:
        final d = DateTime(a.year, a.month, a.day);
        return (start: d, end: d);
      case AttendancePeriod.mingguan:
        final start =
            DateTime(a.year, a.month, a.day).subtract(Duration(days: a.weekday - 1));
        final end = DateTime(start.year, start.month, start.day + 6);
        return (start: start, end: end);
      case AttendancePeriod.bulanan:
        final start = DateTime(a.year, a.month, 1);
        final end = DateTime(a.year, a.month + 1, 0);
        return (start: start, end: end);
      case AttendancePeriod.tahunan:
        return (
          start: DateTime(a.year, 1, 1),
          end: DateTime(a.year, 12, 31),
        );
    }
  }

  String _periodTitle(AttendancePeriod p) {
    switch (p) {
      case AttendancePeriod.harian:
        return 'Harian';
      case AttendancePeriod.mingguan:
        return 'Mingguan';
      case AttendancePeriod.bulanan:
        return 'Bulanan';
      case AttendancePeriod.tahunan:
        return 'Tahunan';
    }
  }

  String _periodRangeLabel(DateTime start, DateTime end) {
    switch (_period) {
      case AttendancePeriod.harian:
        return '${start.day} ${_bulanPanjang[start.month - 1]} ${start.year}';
      case AttendancePeriod.mingguan:
        return '${start.day} ${_bulanPendek[start.month - 1]} ${start.year}'
            ' – ${end.day} ${_bulanPendek[end.month - 1]} ${end.year}';
      case AttendancePeriod.bulanan:
        return '${_bulanPanjang[start.month - 1]} ${start.year}';
      case AttendancePeriod.tahunan:
        return 'Tahun ${start.year}';
    }
  }

  String _periodFileSlug(DateTime start, DateTime end) {
    switch (_period) {
      case AttendancePeriod.harian:
        return 'Harian_${formatDateKey(start)}';
      case AttendancePeriod.mingguan:
        return 'Mingguan_${formatDateKey(start)}_sd_${formatDateKey(end)}';
      case AttendancePeriod.bulanan:
        return 'Bulanan_${start.year}-${start.month.toString().padLeft(2, '0')}';
      case AttendancePeriod.tahunan:
        return 'Tahunan_${start.year}';
    }
  }

  void _shiftPeriod(int step) {
    setState(() {
      switch (_period) {
        case AttendancePeriod.harian:
          _anchorDate = DateTime(
            _anchorDate.year,
            _anchorDate.month,
            _anchorDate.day + step,
          );
          break;
        case AttendancePeriod.mingguan:
          _anchorDate = DateTime(
            _anchorDate.year,
            _anchorDate.month,
            _anchorDate.day + (7 * step),
          );
          break;
        case AttendancePeriod.bulanan:
          _anchorDate = DateTime(_anchorDate.year, _anchorDate.month + step, 1);
          break;
        case AttendancePeriod.tahunan:
          _anchorDate = DateTime(_anchorDate.year + step, 1, 1);
          break;
      }
    });
  }

  Color _rateColor(double rate) {
    if (rate >= 85) return CopasColors.emerald;
    if (rate >= 65) return CopasColors.amber700;
    return CopasColors.danger;
  }

  Future<void> _exportReport({
    required bool asExcel,
    required DateTime start,
    required DateTime end,
    required List<AttendanceSummary> summaries,
    required List<AttendanceRecord> records,
  }) async {
    final title = _periodTitle(_period);
    final label = _periodRangeLabel(start, end);
    final slug = _periodFileSlug(start, end);
    final filename = 'Laporan_Presensi_$slug.${asExcel ? 'xls' : 'csv'}';
    final content = asExcel
        ? ExcelExporter.buildAttendanceExcelXml(
            periodTitle: title,
            periodRangeLabel: label,
            summaries: summaries,
            records: records,
          )
        : ExcelExporter.buildAttendanceCsv(
            periodTitle: title,
            periodRangeLabel: label,
            summaries: summaries,
            records: records,
          );
    final mimeType = asExcel ? 'application/vnd.ms-excel' : 'text/csv';

    final downloaded = await downloadTextFile(
      filename: filename,
      content: content,
      mimeType: mimeType,
    );
    if (!mounted) return;
    if (downloaded) {
      showAppToast(context, 'File $filename berhasil diunduh!');
      return;
    }

    // Fallback untuk non-web (Android / iOS / Desktop)
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text('Export Laporan Presensi ($title)'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640, maxHeight: 360),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Nama file disarankan: $filename',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: SingleChildScrollView(
                    child: SelectableText(
                      content,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: content));
              showAppToast(ctx, 'Isi $filename berhasil disalin!');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: CopasColors.emerald,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.copy, size: 16),
            label: const Text('Salin File'),
          ),
        ],
      ),
    );
  }

  void _showEmployeeDetailDialog(
    AttendanceSummary summary,
    String periodRangeLabel,
  ) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(summary.employeeName),
            const SizedBox(height: 2),
            Text(
              '${summary.role} • ${_periodTitle(_period)}: $periodRangeLabel',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.normal,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620, maxHeight: 400),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Text(
                  'Hadir: ${summary.presentDays}/${summary.totalDaysInPeriod} hari '
                  '(${summary.attendanceRate.toStringAsFixed(1)}%)  •  '
                  'Tidak Hadir: ${summary.absentDays}  •  '
                  'Total Jam: ${summary.totalDurationText}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: CopasColors.amber700,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: summary.records.isEmpty
                    ? Center(
                        child: Text(
                          'Belum ada catatan presensi pada periode ini.',
                          style: TextStyle(color: Colors.grey.shade500),
                        ),
                      )
                    : SingleChildScrollView(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            headingRowColor:
                                WidgetStateProperty.all(Colors.grey.shade50),
                            columns: const [
                              DataColumn(label: Text('Tanggal')),
                              DataColumn(label: Text('Masuk')),
                              DataColumn(label: Text('Pulang')),
                              DataColumn(label: Text('Durasi')),
                              DataColumn(label: Text('Status')),
                            ],
                            rows: summary.records.map((r) {
                              final done = r.status == 'Selesai Shift';
                              return DataRow(
                                cells: [
                                  DataCell(Text(r.date)),
                                  DataCell(Text(r.clockIn)),
                                  DataCell(Text(r.clockOut)),
                                  DataCell(Text(r.durationText)),
                                  DataCell(
                                    Text(
                                      r.status,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: done
                                            ? CopasColors.emerald
                                            : CopasColors.amber700,
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
              backgroundColor: CopasColors.amber600,
              foregroundColor: Colors.white,
            ),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Widget _kpiCard(String label, String value, String subtitle, Color accent) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyTable(List<AttendanceRecord> rows) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(Colors.grey.shade50),
          columns: const [
            DataColumn(label: Text('Karyawan & Role')),
            DataColumn(label: Text('Jam Masuk')),
            DataColumn(label: Text('Jam Pulang')),
            DataColumn(label: Text('Durasi')),
            DataColumn(label: Text('Status')),
          ],
          rows: rows.map((r) {
            final isPresent = r.status != 'Belum Presensi';
            return DataRow(
              cells: [
                DataCell(
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r.employeeName,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${r.role} • ${r.employeeId}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
                DataCell(
                  Text(
                    r.clockIn,
                    style: TextStyle(
                      color: isPresent
                          ? CopasColors.emerald
                          : Colors.grey.shade500,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                DataCell(Text(r.clockOut)),
                DataCell(
                  Text(
                    r.durationText,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: CopasColors.amber700,
                    ),
                  ),
                ),
                DataCell(
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isPresent
                          ? const Color(0xFFD1FAE5)
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      r.status,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: isPresent
                            ? CopasColors.emerald
                            : Colors.grey.shade600,
                      ),
                    ),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildSummaryTable(
    List<AttendanceSummary> summaries,
    String periodRangeLabel,
  ) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(Colors.grey.shade50),
          columns: const [
            DataColumn(label: Text('Karyawan & Role')),
            DataColumn(label: Text('Hadir')),
            DataColumn(label: Text('Selesai Shift')),
            DataColumn(label: Text('Blm Pulang')),
            DataColumn(label: Text('Tidak Hadir')),
            DataColumn(label: Text('Total Jam Kerja')),
            DataColumn(label: Text('Kehadiran (%)')),
            DataColumn(label: Text('Rincian')),
          ],
          rows: summaries.map((s) {
            final color = _rateColor(s.attendanceRate);
            return DataRow(
              cells: [
                DataCell(
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.employeeName,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${s.role} • ${s.employeeId}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
                DataCell(
                  Text(
                    '${s.presentDays} / ${s.totalDaysInPeriod}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: CopasColors.emerald,
                    ),
                  ),
                ),
                DataCell(Text('${s.completedShifts}')),
                DataCell(
                  Text(
                    '${s.incompleteShifts}',
                    style: TextStyle(
                      color: s.incompleteShifts > 0
                          ? CopasColors.amber700
                          : Colors.grey.shade600,
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    '${s.absentDays}',
                    style: TextStyle(
                      fontWeight: s.absentDays > 0
                          ? FontWeight.w600
                          : FontWeight.normal,
                      color: s.absentDays > 0
                          ? CopasColors.danger
                          : Colors.grey.shade600,
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    s.totalDurationText,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: CopasColors.amber700,
                    ),
                  ),
                ),
                DataCell(
                  SizedBox(
                    width: 120,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${s.attendanceRate.toStringAsFixed(1)}%',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: (s.attendanceRate / 100).clamp(0.0, 1.0),
                            minHeight: 6,
                            backgroundColor: Colors.grey.shade200,
                            color: color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                DataCell(
                  TextButton.icon(
                    onPressed: () =>
                        _showEmployeeDetailDialog(s, periodRangeLabel),
                    icon: const Icon(Icons.visibility_outlined, size: 16),
                    label: const Text('Detail'),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildYearlyMonthlyBreakdown(int year, String? employeeId) {
    final rows = List.generate(12, (idx) {
      final month = idx + 1;
      final start = DateTime(year, month, 1);
      final end = DateTime(year, month + 1, 0);
      final list = store.getAttendanceSummaries(
        start: start,
        end: end,
        employeeId: employeeId,
      );
      final eff = list.fold<int>(0, (s, e) => s + e.totalDaysInPeriod);
      final present = list.fold<int>(0, (s, e) => s + e.presentDays);
      final absent = list.fold<int>(0, (s, e) => s + e.absentDays);
      final mins = list.fold<int>(0, (s, e) => s + e.totalMinutes);
      final rate = eff > 0 ? (present / eff) * 100 : 0.0;
      return (
        monthName: _bulanPanjang[idx],
        eff: eff,
        present: present,
        absent: absent,
        mins: mins,
        rate: rate,
      );
    });

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rekap Per Bulan — Tahun $year',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(Colors.grey.shade50),
              columns: const [
                DataColumn(label: Text('Bulan')),
                DataColumn(label: Text('Hadir / Efektif')),
                DataColumn(label: Text('Tidak Hadir')),
                DataColumn(label: Text('Total Jam Kerja')),
                DataColumn(label: Text('Persentase Kehadiran')),
              ],
              rows: rows.map((m) {
                final color = m.eff == 0 ? Colors.grey : _rateColor(m.rate);
                return DataRow(
                  cells: [
                    DataCell(
                      Text(
                        m.monthName,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    DataCell(Text('${m.present} / ${m.eff}')),
                    DataCell(Text('${m.absent}')),
                    DataCell(
                      Text('${m.mins ~/ 60}j ${m.mins.remainder(60)}m'),
                    ),
                    DataCell(
                      SizedBox(
                        width: 150,
                        child: Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: LinearProgressIndicator(
                                  value: m.eff == 0
                                      ? 0
                                      : (m.rate / 100).clamp(0.0, 1.0),
                                  minHeight: 7,
                                  backgroundColor: Colors.grey.shade200,
                                  color: color,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              width: 44,
                              child: Text(
                                m.eff == 0
                                    ? '-'
                                    : '${m.rate.toStringAsFixed(1)}%',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: color,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final validIds = store.employees.map((e) => e.id).toSet();
    final activeEmployeeFilter =
        (_selectedEmployeeId != null && validIds.contains(_selectedEmployeeId))
            ? _selectedEmployeeId
            : null;

    final range = _currentRange();
    final rangeLabel = _periodRangeLabel(range.start, range.end);

    final summaries = store.getAttendanceSummaries(
      start: range.start,
      end: range.end,
      employeeId: activeEmployeeFilter,
    );

    final exportRecords = _period == AttendancePeriod.harian
        ? store.getAttendanceByDate(
            range.start,
            employeeId: activeEmployeeFilter,
          )
        : store.getAttendanceRecordsInRange(
            start: range.start,
            end: range.end,
            employeeId: activeEmployeeFilter,
          );

    final totalPresent = summaries.fold<int>(0, (s, e) => s + e.presentDays);
    final totalEffective =
        summaries.fold<int>(0, (s, e) => s + e.totalDaysInPeriod);
    final totalAbsent = summaries.fold<int>(0, (s, e) => s + e.absentDays);
    final totalIncomplete =
        summaries.fold<int>(0, (s, e) => s + e.incompleteShifts);
    final totalMinutes = summaries.fold<int>(0, (s, e) => s + e.totalMinutes);
    final overallRate =
        totalEffective > 0 ? (totalPresent / totalEffective) * 100 : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Monitoring & Laporan Presensi',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'Pantau kehadiran Harian serta rekap laporan Mingguan, Bulanan, dan Tahunan.',
                  style: TextStyle(fontSize: 13.5, color: Colors.grey.shade600),
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    final added = store.seedSampleAttendance();
                    showAppToast(
                      context,
                      added > 0
                          ? '$added catatan presensi contoh ditambahkan untuk uji laporan.'
                          : 'Data contoh sudah tersedia.',
                      isInfo: added == 0,
                    );
                  },
                  icon: const Icon(Icons.auto_graph, size: 16),
                  label: const Text('Data Contoh'),
                ),
                ElevatedButton.icon(
                  onPressed: () => _exportReport(
                    asExcel: true,
                    start: range.start,
                    end: range.end,
                    summaries: summaries,
                    records: exportRecords,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CopasColors.emerald,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.table_view, size: 16),
                  label: const Text('Export Excel (.xls)'),
                ),
                ElevatedButton.icon(
                  onPressed: () => _exportReport(
                    asExcel: false,
                    start: range.start,
                    end: range.end,
                    summaries: summaries,
                    records: exportRecords,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey.shade900,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.download, size: 16),
                  label: const Text('Export CSV'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Toolbar filter periode, navigasi tanggal, & filter karyawan
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              // Pilihan mode periode
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: AttendancePeriod.values.map((p) {
                  final active = _period == p;
                  return ChoiceChip(
                    label: Text(_periodTitle(p)),
                    selected: active,
                    selectedColor: const Color(0xFFFEF3C7),
                    labelStyle: TextStyle(
                      fontWeight: active ? FontWeight.bold : FontWeight.w500,
                      color:
                          active ? CopasColors.amber700 : Colors.grey.shade700,
                    ),
                    side: BorderSide(
                      color:
                          active ? CopasColors.amber500 : Colors.grey.shade300,
                    ),
                    onSelected: (_) => setState(() => _period = p),
                  );
                }).toList(),
              ),

              // Navigasi periode < Label > Hari Ini
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Periode Sebelumnya',
                    onPressed: () => _shiftPeriod(-1),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 160),
                    child: Text(
                      rangeLabel,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13.5,
                        color: CopasColors.brown900,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Periode Berikutnya',
                    onPressed: () => _shiftPeriod(1),
                    icon: const Icon(Icons.chevron_right),
                  ),
                  TextButton(
                    onPressed: () =>
                        setState(() => _anchorDate = DateTime.now()),
                    child: const Text('Saat Ini'),
                  ),
                ],
              ),

              // Filter Karyawan
              SizedBox(
                width: 220,
                child: DropdownButtonFormField<String>(
                  value: activeEmployeeFilter ?? 'ALL',
                  isExpanded: true,
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: 'ALL',
                      child: Text('Semua Karyawan'),
                    ),
                    ...store.employees.map(
                      (e) => DropdownMenuItem(
                        value: e.id,
                        child: Text(
                          '${e.name} (${e.role})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                  onChanged: (v) {
                    setState(() {
                      _selectedEmployeeId = (v == null || v == 'ALL') ? null : v;
                    });
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // KPI Ringkasan
        LayoutBuilder(
          builder: (_, constraints) {
            final cols = constraints.maxWidth >= 900
                ? 4
                : constraints.maxWidth >= 520
                    ? 2
                    : 1;
            const spacing = 14.0;
            final cardWidth =
                (constraints.maxWidth - (spacing * (cols - 1))) / cols;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                SizedBox(
                  width: cardWidth,
                  child: _kpiCard(
                    'Total Kehadiran',
                    '$totalPresent / $totalEffective',
                    'Hari hadir / hari efektif',
                    CopasColors.emerald,
                  ),
                ),
                SizedBox(
                  width: cardWidth,
                  child: _kpiCard(
                    'Tingkat Kehadiran',
                    '${overallRate.toStringAsFixed(1)}%',
                    'Periode ${_periodTitle(_period)}',
                    _rateColor(overallRate),
                  ),
                ),
                SizedBox(
                  width: cardWidth,
                  child: _kpiCard(
                    'Akumulasi Jam Kerja',
                    '${totalMinutes ~/ 60}j ${totalMinutes.remainder(60)}m',
                    'Total jam tercatat',
                    CopasColors.amber700,
                  ),
                ),
                SizedBox(
                  width: cardWidth,
                  child: _kpiCard(
                    'Tidak Hadir / Blm Pulang',
                    '$totalAbsent ',
                    '$totalIncomplete shift belum pulang',
                    totalAbsent > 0 ? CopasColors.danger : Colors.grey.shade600,
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 18),

        // Tabel Utama
        if (_period == AttendancePeriod.harian)
          _buildDailyTable(exportRecords)
        else ...[
          _buildSummaryTable(summaries, rangeLabel),
          if (_period == AttendancePeriod.tahunan) ...[
            const SizedBox(height: 18),
            _buildYearlyMonthlyBreakdown(
              range.start.year,
              activeEmployeeFilter,
            ),
          ],
        ],
      ],
    );
  }
}