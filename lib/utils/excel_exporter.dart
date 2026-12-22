import '../state/erp_store.dart';
import 'formatters.dart';
import '../models/erp_models.dart';

class ExcelExporter {
  static String _xmlEscape(String input) {
    return input
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&apos;');
  }

  static String _csvEscape(String input) {
    final escaped = input.replaceAll('"', '""');
    return '"$escaped"';
  }

  static String _cellString(String value, {String? styleId}) {
    final styleAttr = styleId != null ? ' ss:StyleID="$styleId"' : '';
    return '<Cell$styleAttr><Data ss:Type="String">${_xmlEscape(value)}</Data></Cell>';
  }

  static String _cellNumber(num value, {String? styleId}) {
    final styleAttr = styleId != null ? ' ss:StyleID="$styleId"' : '';
    return '<Cell$styleAttr><Data ss:Type="Number">$value</Data></Cell>';
  }

  static String _row(List<String> cells) => '<Row>${cells.join()}</Row>\n';

  /// Menghasilkan Excel XML SpreadsheetML (.xls) dengan 4 worksheet asli.
  static String buildExcelXml(ErpStore store) {
    final buf = StringBuffer();
    buf.writeln('<?xml version="1.0" encoding="UTF-8"?>');
    buf.writeln('<?mso-application progid="Excel.Sheet"?>');
    buf.writeln(
      '<Workbook xmlns="urn:schemas-microsoft-com:office:spreadsheet" '
      'xmlns:ss="urn:schemas-microsoft-com:office:spreadsheet">',
    );
    buf.writeln('<Styles>');
    buf.writeln(
      '<Style ss:ID="Header"><Font ss:Bold="1" ss:Color="#FFFFFF"/>'
      '<Interior ss:Color="#92400E" ss:Pattern="Solid"/></Style>',
    );
    buf.writeln('<Style ss:ID="Bold"><Font ss:Bold="1"/></Style>');
    buf.writeln('</Styles>');

    // Sheet 1: Ringkasan
    buf.writeln('<Worksheet ss:Name="Ringkasan"><Table>');
    buf.write(_row([
      _cellString('Keterangan', styleId: 'Header'),
      _cellString('Nilai', styleId: 'Header'),
    ]));
    buf.write(_row([
      _cellString('Tanggal Export'),
      _cellString(formatDateTimeId(DateTime.now())),
    ]));
    buf.write(_row([
      _cellString('Jumlah Pesanan Lunas'),
      _cellNumber(store.paidOrdersCount),
    ]));
    buf.write(_row([
      _cellString('Total Pemasukan Pesanan (Rp)'),
      _cellNumber(store.orderRevenue),
    ]));
    buf.write(_row([
      _cellString('Total Pemasukan Reservasi / DP (Rp)'),
      _cellNumber(store.bookingRevenue),
    ]));
    buf.write(_row([
      _cellString('GRAND TOTAL PEMASUKAN (Rp)', styleId: 'Bold'),
      _cellNumber(store.totalRevenue, styleId: 'Bold'),
    ]));
    buf.writeln('</Table></Worksheet>');

    // Sheet 2: Pesanan & Pemasukan
    buf.writeln('<Worksheet ss:Name="Pesanan &amp; Pemasukan"><Table>');
    buf.write(_row([
      _cellString('ID Pesanan', styleId: 'Header'),
      _cellString('Tanggal', styleId: 'Header'),
      _cellString('Jam', styleId: 'Header'),
      _cellString('Meja', styleId: 'Header'),
      _cellString('Pelanggan', styleId: 'Header'),
      _cellString('Daftar Menu', styleId: 'Header'),
      _cellString('Total (Rp)', styleId: 'Header'),
      _cellString('Status Dapur', styleId: 'Header'),
      _cellString('Status Bayar', styleId: 'Header'),
      _cellString('Metode Bayar', styleId: 'Header'),
      _cellString('Waktu Bayar', styleId: 'Header'),
    ]));
    for (final o in store.orders) {
      buf.write(_row([
        _cellString(o.id),
        _cellString(o.date),
        _cellString(o.time),
        _cellString(o.table),
        _cellString(o.customer),
        _cellString(o.itemsSummary),
        _cellNumber(o.total),
        _cellString(o.kitchenStatus),
        _cellString(o.paymentStatus),
        _cellString(o.paymentMethod),
        _cellString(o.paidAt),
      ]));
    }
    buf.write(_row([
      _cellString(''),
      _cellString(''),
      _cellString(''),
      _cellString(''),
      _cellString(''),
      _cellString('TOTAL PEMASUKAN PESANAN (LUNAS)', styleId: 'Bold'),
      _cellNumber(store.orderRevenue, styleId: 'Bold'),
    ]));
    buf.writeln('</Table></Worksheet>');

    // Sheet 3: Reservasi
    buf.writeln('<Worksheet ss:Name="Reservasi"><Table>');
    buf.write(_row([
      _cellString('Kode Booking', styleId: 'Header'),
      _cellString('Nama', styleId: 'Header'),
      _cellString('WhatsApp', styleId: 'Header'),
      _cellString('Tanggal', styleId: 'Header'),
      _cellString('Jam', styleId: 'Header'),
      _cellString('Meja', styleId: 'Header'),
      _cellString('Orang', styleId: 'Header'),
      _cellString('Status Bayar', styleId: 'Header'),
      _cellString('Check-in', styleId: 'Header'),
      _cellString('Total Dibayar (Rp)', styleId: 'Header'),
      _cellString('Metode Bayar', styleId: 'Header'),
    ]));
    for (final r in store.reservations) {
      buf.write(_row([
        _cellString(r.code),
        _cellString(r.name),
        _cellString(r.phone),
        _cellString(r.date),
        _cellString(r.time),
        _cellString(r.table),
        _cellNumber(r.pax),
        _cellString(r.status),
        _cellString(r.checkedIn ? 'Sudah Check-in' : 'Belum'),
        _cellNumber(r.paidAmount),
        _cellString(r.paymentMethod),
      ]));
    }
    buf.writeln('</Table></Worksheet>');

    // Sheet 4: Stok Bahan Baku
    buf.writeln('<Worksheet ss:Name="Stok Bahan Baku"><Table>');
    buf.write(_row([
      _cellString('Kode', styleId: 'Header'),
      _cellString('Nama Bahan', styleId: 'Header'),
      _cellString('Stok', styleId: 'Header'),
      _cellString('Batas Min', styleId: 'Header'),
      _cellString('Satuan', styleId: 'Header'),
      _cellString('Status', styleId: 'Header'),
      _cellString('Supplier', styleId: 'Header'),
      _cellString('WhatsApp', styleId: 'Header'),
    ]));
    for (final i in store.ingredients) {
      buf.write(_row([
        _cellString(i.code),
        _cellString(i.name),
        _cellNumber(i.stock),
        _cellNumber(i.minStock),
        _cellString(i.unit),
        _cellString(i.isLow ? 'Menipis' : 'Aman'),
        _cellString(i.supplier),
        _cellString(i.phone),
      ]));
    }
    buf.writeln('</Table></Worksheet>');

    buf.writeln('</Workbook>');
    return buf.toString();
  }

  /// Menghasilkan CSV UTF-8 dengan BOM agar rapi dibuka di Microsoft Excel.
  static String buildCsv(ErpStore store) {
    final buf = StringBuffer('\uFEFF');
    buf.writeln('RINGKASAN PEMASUKAN WARUNG COPAS');
    buf.writeln('Keterangan,Nilai');
    buf.writeln('Pesanan Lunas,${store.paidOrdersCount}');
    buf.writeln('Pemasukan Pesanan (Rp),${store.orderRevenue}');
    buf.writeln('Pemasukan Reservasi (Rp),${store.bookingRevenue}');
    buf.writeln('GRAND TOTAL PEMASUKAN (Rp),${store.totalRevenue}');
    buf.writeln();
    buf.writeln('DETAIL PESANAN & PEMASUKAN');
    buf.writeln(
      'ID Pesanan,Tanggal,Jam,Meja,Pelanggan,Daftar Menu,Total (Rp),'
      'Status Dapur,Status Bayar,Metode Bayar,Waktu Bayar',
    );
    for (final o in store.orders) {
      buf.writeln([
        _csvEscape(o.id),
        _csvEscape(o.date),
        _csvEscape(o.time),
        _csvEscape(o.table),
        _csvEscape(o.customer),
        _csvEscape(o.itemsSummary),
        o.total,
        _csvEscape(o.kitchenStatus),
        _csvEscape(o.paymentStatus),
        _csvEscape(o.paymentMethod),
        _csvEscape(o.paidAt),
      ].join(','));
    }
    buf.writeln();
    buf.writeln('DATA RESERVASI');
    buf.writeln(
      'Kode,Nama,WhatsApp,Tanggal,Jam,Meja,Orang,Status,Check-in,Dibayar (Rp),Metode',
    );
    for (final r in store.reservations) {
      buf.writeln([
        _csvEscape(r.code),
        _csvEscape(r.name),
        _csvEscape(r.phone),
        _csvEscape(r.date),
        _csvEscape(r.time),
        _csvEscape(r.table),
        r.pax,
        _csvEscape(r.status),
        _csvEscape(r.checkedIn ? 'Sudah Check-in' : 'Belum'),
        r.paidAmount,
        _csvEscape(r.paymentMethod),
      ].join(','));
    }
    buf.writeln();
    buf.writeln('STOK BAHAN BAKU');
    buf.writeln('Kode,Nama Bahan,Stok,Batas Min,Satuan,Status,Supplier,WhatsApp');
    for (final i in store.ingredients) {
      buf.writeln([
        _csvEscape(i.code),
        _csvEscape(i.name),
        i.stock,
        i.minStock,
        _csvEscape(i.unit),
        _csvEscape(i.isLow ? 'Menipis' : 'Aman'),
        _csvEscape(i.supplier),
        _csvEscape(i.phone),
      ].join(','));
    }
    return buf.toString();
  }

  /// Export laporan presensi Excel XML (.xls) 2 worksheet: Rekap & Rincian Harian.
  static String buildAttendanceExcelXml({
    required String periodTitle,
    required String periodRangeLabel,
    required List<AttendanceSummary> summaries,
    required List<AttendanceRecord> records,
  }) {
    final buf = StringBuffer();
    buf.writeln('<?xml version="1.0" encoding="UTF-8"?>');
    buf.writeln('<?mso-application progid="Excel.Sheet"?>');
    buf.writeln(
      '<Workbook xmlns="urn:schemas-microsoft-com:office:spreadsheet" '
      'xmlns:ss="urn:schemas-microsoft-com:office:spreadsheet">',
    );
    buf.writeln('<Styles>');
    buf.writeln(
      '<Style ss:ID="Header"><Font ss:Bold="1" ss:Color="#FFFFFF"/>'
      '<Interior ss:Color="#92400E" ss:Pattern="Solid"/></Style>',
    );
    buf.writeln('<Style ss:ID="Bold"><Font ss:Bold="1"/></Style>');
    buf.writeln('</Styles>');

    // Sheet 1: Rekap Presensi
    buf.writeln('<Worksheet ss:Name="Rekap Presensi"><Table>');
    buf.write(_row([
      _cellString('Laporan', styleId: 'Bold'),
      _cellString('Laporan Presensi $periodTitle — $periodRangeLabel'),
    ]));
    buf.write(_row([
      _cellString('Tanggal Export', styleId: 'Bold'),
      _cellString(formatDateTimeId(DateTime.now())),
    ]));
    buf.write(_row([_cellString('')]));
    buf.write(_row([
      _cellString('ID Karyawan', styleId: 'Header'),
      _cellString('Nama Karyawan', styleId: 'Header'),
      _cellString('Role', styleId: 'Header'),
      _cellString('Hari Efektif', styleId: 'Header'),
      _cellString('Hadir', styleId: 'Header'),
      _cellString('Selesai Shift', styleId: 'Header'),
      _cellString('Belum Pulang', styleId: 'Header'),
      _cellString('Tidak Hadir', styleId: 'Header'),
      _cellString('Total Jam Kerja', styleId: 'Header'),
      _cellString('Persentase (%)', styleId: 'Header'),
    ]));

    int totalEff = 0;
    int totalPresent = 0;
    int totalCompleted = 0;
    int totalIncomplete = 0;
    int totalAbsent = 0;
    int totalMins = 0;

    for (final s in summaries) {
      totalEff += s.totalDaysInPeriod;
      totalPresent += s.presentDays;
      totalCompleted += s.completedShifts;
      totalIncomplete += s.incompleteShifts;
      totalAbsent += s.absentDays;
      totalMins += s.totalMinutes;

      buf.write(_row([
        _cellString(s.employeeId),
        _cellString(s.employeeName),
        _cellString(s.role),
        _cellNumber(s.totalDaysInPeriod),
        _cellNumber(s.presentDays),
        _cellNumber(s.completedShifts),
        _cellNumber(s.incompleteShifts),
        _cellNumber(s.absentDays),
        _cellString(s.totalDurationText),
        _cellNumber(double.parse(s.attendanceRate.toStringAsFixed(1))),
      ]));
    }

    final totalRate = totalEff > 0 ? (totalPresent / totalEff) * 100 : 0.0;
    final totalDurText = '${totalMins ~/ 60}j ${totalMins.remainder(60)}m';
    buf.write(_row([
      _cellString(''),
      _cellString('TOTAL / RATA-RATA', styleId: 'Bold'),
      _cellString(''),
      _cellNumber(totalEff, styleId: 'Bold'),
      _cellNumber(totalPresent, styleId: 'Bold'),
      _cellNumber(totalCompleted, styleId: 'Bold'),
      _cellNumber(totalIncomplete, styleId: 'Bold'),
      _cellNumber(totalAbsent, styleId: 'Bold'),
      _cellString(totalDurText, styleId: 'Bold'),
      _cellNumber(
        double.parse(totalRate.toStringAsFixed(1)),
        styleId: 'Bold',
      ),
    ]));
    buf.writeln('</Table></Worksheet>');

    // Sheet 2: Rincian Harian
    buf.writeln('<Worksheet ss:Name="Rincian Harian"><Table>');
    buf.write(_row([
      _cellString('Tanggal', styleId: 'Header'),
      _cellString('ID Karyawan', styleId: 'Header'),
      _cellString('Nama Karyawan', styleId: 'Header'),
      _cellString('Role', styleId: 'Header'),
      _cellString('Jam Masuk', styleId: 'Header'),
      _cellString('Jam Pulang', styleId: 'Header'),
      _cellString('Durasi', styleId: 'Header'),
      _cellString('Status', styleId: 'Header'),
    ]));
    for (final r in records) {
      buf.write(_row([
        _cellString(r.date),
        _cellString(r.employeeId),
        _cellString(r.employeeName),
        _cellString(r.role),
        _cellString(r.clockIn),
        _cellString(r.clockOut),
        _cellString(r.durationText),
        _cellString(r.status),
      ]));
    }
    buf.writeln('</Table></Worksheet>');

    buf.writeln('</Workbook>');
    return buf.toString();
  }

  /// Export laporan presensi CSV (UTF-8 BOM) untuk Excel / Google Sheets.
  static String buildAttendanceCsv({
    required String periodTitle,
    required String periodRangeLabel,
    required List<AttendanceSummary> summaries,
    required List<AttendanceRecord> records,
  }) {
    final buf = StringBuffer('\uFEFF');
    buf.writeln('LAPORAN PRESENSI ${periodTitle.toUpperCase()} WARUNG COPAS');
    buf.writeln('Periode,${_csvEscape(periodRangeLabel)}');
    buf.writeln('Tanggal Export,${_csvEscape(formatDateTimeId(DateTime.now()))}');
    buf.writeln();
    buf.writeln('REKAP PER KARYAWAN');
    buf.writeln(
      'ID,Nama Karyawan,Role,Hari Efektif,Hadir,Selesai Shift,Belum Pulang,'
      'Tidak Hadir,Total Jam Kerja,Persentase (%)',
    );
    for (final s in summaries) {
      buf.writeln([
        _csvEscape(s.employeeId),
        _csvEscape(s.employeeName),
        _csvEscape(s.role),
        s.totalDaysInPeriod,
        s.presentDays,
        s.completedShifts,
        s.incompleteShifts,
        s.absentDays,
        _csvEscape(s.totalDurationText),
        s.attendanceRate.toStringAsFixed(1),
      ].join(','));
    }
    buf.writeln();
    buf.writeln('RINCIAN PRESENSI HARIAN');
    buf.writeln('Tanggal,ID,Nama Karyawan,Role,Jam Masuk,Jam Pulang,Durasi,Status');
    for (final r in records) {
      buf.writeln([
        _csvEscape(r.date),
        _csvEscape(r.employeeId),
        _csvEscape(r.employeeName),
        _csvEscape(r.role),
        _csvEscape(r.clockIn),
        _csvEscape(r.clockOut),
        _csvEscape(r.durationText),
        _csvEscape(r.status),
      ].join(','));
    }
    return buf.toString();
  }
}