import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/erp_models.dart';
import '../services/auth_service.dart';
import '../state/erp_store.dart';
import '../utils/excel_exporter.dart';
import '../utils/formatters.dart';
import '../widgets/app_shell.dart';
import '../widgets/sales_chart.dart';
import 'presensi_page.dart';
import '../utils/file_downloader.dart';
import '../utils/external_launcher.dart';

class AdminPage extends StatefulWidget {
  final ErpStore store;
  final AuthService authService;

  const AdminPage({super.key, required this.store, required this.authService});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  int _selectedIndex = 0;

  static const _navItems = [
    ErpNavItem(icon: Icons.pie_chart_outline, label: 'Dashboard'),
    ErpNavItem(icon: Icons.restaurant_menu, label: 'Manajemen Menu'),
    ErpNavItem(
      icon: Icons.manage_accounts_outlined,
      label: 'Manajemen Pengguna',
    ),
    ErpNavItem(
      icon: Icons.assignment_ind_outlined,
      label: 'Monitoring Presensi',
    ),
    ErpNavItem(
      icon: Icons.inventory_2_outlined,
      label: 'Monitoring Inventaris',
    ),
    ErpNavItem(
      icon: Icons.event_available_outlined,
      label: 'Monitoring Reservasi',
    ),
    ErpNavItem(
      icon: Icons.file_download_outlined,
      label: 'Laporan Operasional',
    ),
    ErpNavItem(icon: Icons.table_restaurant_outlined, label: 'Manajemen Meja'),
  ];

  ErpStore get store => widget.store;

  void _openMenuDialog([MenuItem? existing]) {
    String name = existing?.name ?? '';
    String category = existing?.category ?? 'Minuman';
    int? price = existing?.price;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Text(existing == null ? 'Tambah Menu Baru' : 'Edit Menu'),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  initialValue: name,
                  decoration: const InputDecoration(labelText: 'Nama Menu'),
                  onChanged: (v) => name = v,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: category,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  items: const ['Minuman', 'Makanan', 'Snack']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => category = v);
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: existing?.price.toString() ?? '',
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Harga (Rp)',
                    hintText: 'Cth. 18000',
                  ),
                  onChanged: (v) => price = int.tryParse(v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                final validPrice = price;
                if (name.trim().isEmpty ||
                    validPrice == null ||
                    validPrice <= 0) {
                  showAppToast(
                    ctx,
                    'Mohon isi nama dan harga dengan benar (angka > 0).',
                    isError: true,
                  );
                  return;
                }
                if (existing == null) {
                  store.addMenu(
                    name: name,
                    category: category,
                    price: validPrice,
                  );
                  showAppToast(context, 'Menu baru berhasil ditambahkan.');
                } else {
                  store.updateMenu(
                    id: existing.id,
                    name: name,
                    category: category,
                    price: validPrice,
                  );
                  showAppToast(context, 'Menu berhasil diperbarui.');
                }
                Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: CopasColors.amber600,
                foregroundColor: Colors.white,
              ),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  void _openAddEmployeeDialog() {
    String name = '';
    String role = 'Kasir';
    String shift = 'Shift Pagi (08:00 - 16:00)';

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text('Form Pendaftaran Pegawai Baru'),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Nama Lengkap',
                    hintText: 'Cth. Rian Karyawan',
                  ),
                  onChanged: (v) => name = v,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: role,
                  decoration: const InputDecoration(
                    labelText: 'Role / Hak Akses',
                  ),
                  items: const ['Kasir', 'Pelayan', 'Dapur', 'Admin']
                      .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => role = v);
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: shift,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Jadwal Shift Kerja',
                  ),
                  items:
                      const [
                            'Shift Pagi (08:00 - 16:00)',
                            'Shift Siang (14:00 - 22:00)',
                            'Shift Malam (22:00 - 06:00)',
                          ]
                          .map(
                            (s) => DropdownMenuItem(value: s, child: Text(s)),
                          )
                          .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => shift = v);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                if (name.trim().isEmpty) {
                  showAppToast(
                    ctx,
                    'Mohon masukkan nama lengkap pegawai.',
                    isError: true,
                  );
                  return;
                }
                store.addEmployee(name: name, role: role, shift: shift);
                Navigator.pop(ctx);
                showAppToast(context, 'Pegawai $name berhasil didaftarkan.');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: CopasColors.amber600,
                foregroundColor: Colors.white,
              ),
              child: const Text('Simpan Pegawai'),
            ),
          ],
        ),
      ),
    );
  }

  void _openUpdateStockDialog(Ingredient ing) {
    int? stock = ing.stock;
    int? minStock = ing.minStock;

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text('Update Stok: ${ing.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              initialValue: ing.stock.toString(),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(labelText: 'Stok Baru (${ing.unit})'),
              onChanged: (v) => stock = int.tryParse(v),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: ing.minStock.toString(),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Batas Minimum Stok',
              ),
              onChanged: (v) => minStock = int.tryParse(v),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final validStock = stock;
              final validMin = minStock;
              if (validStock == null || validMin == null) {
                showAppToast(
                  ctx,
                  'Stok dan batas minimum harus berupa angka bulat.',
                  isError: true,
                );
                return;
              }
              store.updateIngredientStock(
                code: ing.code,
                stock: validStock,
                minStock: validMin,
              );
              Navigator.pop(ctx);
              showAppToast(context, 'Stok ${ing.name} berhasil diperbarui.');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: CopasColors.amber600,
              foregroundColor: Colors.white,
            ),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _openAddIngredientDialog() {
    String name = '';
    int? stock = 10;
    int? minStock = 3;
    String unit = 'Kg';
    String supplier = '';
    String phone = '';

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Tambah Bahan Baku Baru'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'Nama Bahan Baku'),
                onChanged: (v) => name = v,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: '10',
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(labelText: 'Stok Awal'),
                      onChanged: (v) => stock = int.tryParse(v),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      initialValue: '3',
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(labelText: 'Batas Min'),
                      onChanged: (v) => minStock = int.tryParse(v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextFormField(
                initialValue: unit,
                decoration: const InputDecoration(
                  labelText: 'Satuan (Kg / Liter / Pcs)',
                ),
                onChanged: (v) => unit = v,
              ),
              const SizedBox(height: 10),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Nama Supplier'),
                onChanged: (v) => supplier = v,
              ),
              const SizedBox(height: 10),
              TextFormField(
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(15),
                ],
                decoration: const InputDecoration(
                  labelText: 'Nomor WhatsApp Supplier',
                  hintText: '6281234567890',
                ),
                onChanged: (v) => phone = v,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final validStock = stock;
              final validMin = minStock;
              final cleanPhone = phone.replaceAll(RegExp(r'[^0-9]'), '');

              if (name.trim().isEmpty ||
                  validStock == null ||
                  validMin == null) {
                showAppToast(
                  ctx,
                  'Mohon isi nama bahan, stok, dan batas minimum (angka bulat).',
                  isError: true,
                );
                return;
              }
              if (cleanPhone.isNotEmpty &&
                  (cleanPhone.length < 10 || cleanPhone.length > 15)) {
                showAppToast(
                  ctx,
                  'Nomor WhatsApp harus berupa angka 10–15 digit.',
                  isError: true,
                );
                return;
              }
              store.addIngredient(
                name: name,
                stock: validStock,
                minStock: validMin,
                unit: unit,
                supplier: supplier,
                phone: cleanPhone,
              );
              Navigator.pop(ctx);
              showAppToast(context, 'Bahan baku $name berhasil ditambahkan.');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: CopasColors.amber600,
              foregroundColor: Colors.white,
            ),
            child: const Text('Simpan Bahan'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportDirectly({
    required String title,
    required String filename,
    required String content,
    required String mimeType,
  }) async {
    final downloaded = await downloadTextFile(
      filename: filename,
      content: content,
      mimeType: mimeType,
    );
    if (!mounted) return;
    if (downloaded) {
      showAppToast(
        context,
        'File $filename berhasil diunduh ke folder Downloads!',
      );
    } else {
      _showExportPreviewDialog(
        title: title,
        filename: filename,
        content: content,
      );
    }
  }

  void _showExportPreviewDialog({
    required String title,
    required String filename,
    required String content,
  }) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(title),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640, maxHeight: 380),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Nama file disarankan: $filename\n'
                'Salin teks di bawah lalu simpan dengan ekstensi tersebut untuk dibuka di Microsoft Excel.',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 10),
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

  Widget _metricCard(
    String label,
    String value,
    String subtitle,
    Color accent,
  ) {
    return Container(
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

  Widget _buildDashboard() {
    final lowItems = store.lowStockIngredients;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          runSpacing: 12,
          spacing: 12,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Dashboard Pemilik / Admin',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Monitoring real-time operasional Warung Copas.',
                  style: TextStyle(fontSize: 13.5, color: Colors.grey.shade600),
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _openMenuDialog(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CopasColors.amber600,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Tambah Menu'),
                ),
                ElevatedButton.icon(
                  onPressed: () => setState(() => _selectedIndex = 6),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey.shade900,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.download, size: 16),
                  label: const Text('Unduh Laporan'),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    setState(() {});
                    showAppToast(context, 'Dashboard disinkronkan.');
                  },
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('Refresh'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 20),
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
                  child: _metricCard(
                    'Total Pendapatan (Lunas)',
                    formatRupiah(store.totalRevenue),
                    'Pesanan + DP/Lunas Booking',
                    CopasColors.emerald,
                  ),
                ),
                SizedBox(
                  width: cardWidth,
                  child: _metricCard(
                    'Transaksi Pesanan Lunas',
                    '${store.paidOrdersCount} Transaksi',
                    'Tercatat real-time',
                    Colors.blue.shade700,
                  ),
                ),
                SizedBox(
                  width: cardWidth,
                  child: _metricCard(
                    'Pesanan Berjalan',
                    '${store.runningOrdersCount} Pesanan',
                    'Dalam proses dapur / tagihan',
                    CopasColors.amber700,
                  ),
                ),
                SizedBox(
                  width: cardWidth,
                  child: _metricCard(
                    'Total Booking',
                    '${store.reservations.length} Reservasi',
                    'Pemasukan: ${formatRupiah(store.bookingRevenue)}',
                    Colors.purple.shade700,
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (_, constraints) {
            final isWide = constraints.maxWidth >= 900;
            final chartCard = Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Grafik Penjualan Mingguan (Data Aktual)',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 14),
                  WeeklySalesChart(dailyTotals: store.weeklySalesData()),
                ],
              ),
            );

            final alertCard = Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Peringatan Inventaris Dapur',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 14),
                  if (lowItems.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFA7F3D0)),
                      ),
                      child: const Text(
                        'Semua stok bahan baku aman.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: CopasColors.emerald,
                        ),
                      ),
                    )
                  else
                    ...lowItems.map(
                      (i) => Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFFECACA)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    i.name,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.bold,
                                      color: CopasColors.danger,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${i.stock} ${i.unit}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: CopasColors.danger,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Min: ${i.minStock} ${i.unit}. Supplier: ${i.supplier}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFFB91C1C),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                onPressed: () async {
                                  final message =
                                      'Halo ${i.supplier},\n'
                                      'Kami dari Warung Copas ingin memesan restock bahan baku:\n'
                                      '- Bahan: ${i.name} (${i.code})\n'
                                      '- Stok saat ini: ${i.stock} ${i.unit} '
                                      '(batas min: ${i.minStock} ${i.unit})\n\n'
                                      'Mohon info ketersediaan dan estimasi pengirimannya. Terima kasih.';

                                  final waUrl = buildWhatsAppUrl(
                                    phone: i.phone,
                                    message: message,
                                  );
                                  if (waUrl.isEmpty) {
                                    showAppToast(
                                      context,
                                      'Nomor WhatsApp supplier tidak valid.',
                                      isError: true,
                                    );
                                    return;
                                  }

                                  final opened = await openExternalUrl(waUrl);
                                  if (!mounted) return;

                                  if (opened) {
                                    showAppToast(
                                      context,
                                      'Membuka WhatsApp ke ${i.supplier}...',
                                      isInfo: true,
                                    );
                                  } else {
                                    await Clipboard.setData(
                                      ClipboardData(text: waUrl),
                                    );
                                    if (!mounted) return;
                                    showAppToast(
                                      context,
                                      'Gagal membuka otomatis. Link WhatsApp disalin ke clipboard.',
                                      isInfo: true,
                                    );
                                  }
                                },
                                style: TextButton.styleFrom(
                                  backgroundColor: CopasColors.danger,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  minimumSize: Size.zero,
                                ),
                                icon: const Icon(Icons.chat, size: 13),
                                label: const Text(
                                  'Chat WA',
                                  style: TextStyle(fontSize: 11),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () => setState(() => _selectedIndex = 4),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CopasColors.amber600,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Kelola Inventaris'),
                  ),
                ],
              ),
            );

            if (isWide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 2, child: chartCard),
                  const SizedBox(width: 20),
                  Expanded(child: alertCard),
                ],
              );
            }
            return Column(
              children: [chartCard, const SizedBox(height: 16), alertCard],
            );
          },
        ),
        const SizedBox(height: 20),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Riwayat & Monitor Semua Pesanan',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      '${store.orders.length} Total',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: CopasColors.amber700,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              if (store.orders.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      'Tidak ada pesanan tercatat.',
                      style: TextStyle(color: Colors.grey.shade500),
                    ),
                  ),
                )
              else
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('ID')),
                      DataColumn(label: Text('Tanggal')),
                      DataColumn(label: Text('Meja / Pelanggan')),
                      DataColumn(label: Text('Menu')),
                      DataColumn(label: Text('Total')),
                      DataColumn(label: Text('Status Dapur')),
                      DataColumn(label: Text('Status Bayar')),
                      DataColumn(label: Text('Aksi Cepat')),
                    ],
                    rows: store.orders.map((o) {
                      return DataRow(
                        cells: [
                          DataCell(
                            Text(
                              o.id,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: CopasColors.amber700,
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              '${o.date}\n${o.time}',
                              style: const TextStyle(fontSize: 11.5),
                            ),
                          ),
                          DataCell(
                            Text(
                              '${o.table}\n${o.customer}',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                          DataCell(
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 180),
                              child: Text(
                                o.itemsSummary,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              formatRupiah(o.total),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          DataCell(Text(o.kitchenStatus)),
                          DataCell(
                            Text(
                              o.paymentStatus,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: o.isPaid
                                    ? CopasColors.emerald
                                    : CopasColors.amber700,
                              ),
                            ),
                          ),
                          DataCell(
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (o.kitchenStatus == 'Menunggu')
                                  TextButton(
                                    onPressed: () {
                                      store.updateKitchenStatus(
                                        o.id,
                                        'Diproses',
                                      );
                                      showAppToast(
                                        context,
                                        '${o.id} diubah ke Diproses.',
                                      );
                                    },
                                    child: const Text('Proses'),
                                  ),
                                if (o.kitchenStatus == 'Diproses')
                                  TextButton(
                                    onPressed: () {
                                      store.updateKitchenStatus(
                                        o.id,
                                        'Siap Saji',
                                      );
                                      showAppToast(
                                        context,
                                        '${o.id} diubah ke Siap Saji.',
                                      );
                                    },
                                    child: const Text('Siap Saji'),
                                  ),
                                if (o.kitchenStatus == 'Siap Saji')
                                  TextButton(
                                    onPressed: () {
                                      store.markOrderServed(o.id);
                                      showAppToast(
                                        context,
                                        '${o.id} ditandai disajikan.',
                                      );
                                    },
                                    child: const Text('Disajikan'),
                                  ),
                                IconButton(
                                  onPressed: () {
                                    store.cancelOrder(o.id);
                                    showAppToast(
                                      context,
                                      'Pesanan ${o.id} dihapus.',
                                      isError: true,
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: CopasColors.danger,
                                    size: 18,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMenuManagement() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12,
          runSpacing: 10,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Manajemen Menu',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                Text('Tambah, ubah, atau hapus menu makanan dan minuman.'),
              ],
            ),
            ElevatedButton.icon(
              onPressed: () => _openMenuDialog(),
              style: ElevatedButton.styleFrom(
                backgroundColor: CopasColors.amber600,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.add),
              label: const Text('Tambah Menu'),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Menu')),
                DataColumn(label: Text('Kategori')),
                DataColumn(label: Text('Harga')),
                DataColumn(label: Text('Status')),
                DataColumn(label: Text('Aksi')),
              ],
              rows: store.menus.map((m) {
                return DataRow(
                  cells: [
                    DataCell(
                      Text(
                        m.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataCell(Text(m.category)),
                    DataCell(
                      Text(
                        formatRupiah(m.price),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: CopasColors.amber700,
                        ),
                      ),
                    ),
                    const DataCell(
                      Text(
                        'Tersedia',
                        style: TextStyle(
                          color: CopasColors.emerald,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () => _openMenuDialog(m),
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: Colors.blue,
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              store.deleteMenu(m.id);
                              showAppToast(context, 'Menu ${m.name} dihapus.');
                            },
                            icon: const Icon(
                              Icons.delete_outline,
                              color: CopasColors.danger,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUsersManagement() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12,
          runSpacing: 10,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Manajemen Pengguna & Data Karyawan',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Pegawai baru otomatis muncul di dropdown login & tabel presensi.',
                ),
              ],
            ),
            ElevatedButton.icon(
              onPressed: _openAddEmployeeDialog,
              style: ElevatedButton.styleFrom(
                backgroundColor: CopasColors.amber600,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.person_add_alt_1),
              label: const Text('Tambah Pegawai'),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('ID / Nama')),
                DataColumn(label: Text('Role')),
                DataColumn(label: Text('Shift')),
                DataColumn(label: Text('Status')),
                DataColumn(label: Text('Aksi')),
              ],
              rows: store.employees.map((e) {
                return DataRow(
                  cells: [
                    DataCell(
                      Text(
                        '${e.name}\n${e.id}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    DataCell(Text(e.role)),
                    DataCell(Text(e.shift)),
                    DataCell(
                      Text(
                        e.status,
                        style: const TextStyle(
                          color: CopasColors.emerald,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    DataCell(
                      IconButton(
                        onPressed: e.id == store.currentUserId
                            ? null
                            : () {
                                store.removeEmployee(e.id);
                                showAppToast(context, 'Data pegawai dihapus.');
                              },
                        icon: Icon(
                          Icons.delete_outline,
                          color: e.id == store.currentUserId
                              ? Colors.grey
                              : CopasColors.danger,
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInventoryMonitoring() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12,
          runSpacing: 10,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Manajemen & Monitoring Inventaris',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Update stok harian dan hubungi supplier langsung lewat WhatsApp.',
                ),
              ],
            ),
            ElevatedButton.icon(
              onPressed: _openAddIngredientDialog,
              style: ElevatedButton.styleFrom(
                backgroundColor: CopasColors.amber600,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.add),
              label: const Text('Tambah Bahan Baku'),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Bahan Baku')),
                DataColumn(label: Text('Stok Saat Ini')),
                DataColumn(label: Text('Batas Min')),
                DataColumn(label: Text('Supplier & WA')),
                DataColumn(label: Text('Aksi')),
              ],
              rows: store.ingredients.map((i) {
                return DataRow(
                  cells: [
                    DataCell(Text('${i.name}\n${i.code}')),
                    DataCell(
                      Text(
                        '${i.stock} ${i.unit}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: i.isLow ? CopasColors.danger : Colors.black87,
                        ),
                      ),
                    ),
                    DataCell(Text('${i.minStock} ${i.unit}')),
                    DataCell(Text('${i.supplier}\n${i.phone}')),
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextButton.icon(
                            onPressed: () => _openUpdateStockDialog(i),
                            icon: const Icon(Icons.edit, size: 15),
                            label: const Text('Update Stok'),
                          ),

                          TextButton.icon(
                            onPressed: () async {
                              final message =
                                  'Halo ${i.supplier},\n'
                                  'Kami dari Warung Copas ingin memesan restock bahan baku:\n'
                                  '- Bahan: ${i.name} (${i.code})\n'
                                  '- Stok saat ini: ${i.stock} ${i.unit} '
                                  '(batas min: ${i.minStock} ${i.unit})\n\n'
                                  'Mohon info ketersediaan dan estimasi pengirimannya. Terima kasih.';

                              final waUrl = buildWhatsAppUrl(
                                phone: i.phone,
                                message: message,
                              );
                              if (waUrl.isEmpty) {
                                showAppToast(
                                  context,
                                  'Nomor WhatsApp supplier tidak valid.',
                                  isError: true,
                                );
                                return;
                              }

                              final opened = await openExternalUrl(waUrl);
                              if (!mounted) return;

                              if (opened) {
                                showAppToast(
                                  context,
                                  'Membuka WhatsApp ke ${i.supplier}...',
                                  isInfo: true,
                                );
                              } else {
                                await Clipboard.setData(
                                  ClipboardData(text: waUrl),
                                );
                                if (!mounted) return;
                                showAppToast(
                                  context,
                                  'Gagal membuka otomatis. Link WhatsApp disalin ke clipboard.',
                                  isInfo: true,
                                );
                              }
                            },
                            icon: const Icon(
                              Icons.chat,
                              size: 15,
                              color: CopasColors.emerald,
                            ),
                            label: const Text(
                              'WA',
                              style: TextStyle(color: CopasColors.emerald),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReservationMonitoring() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Monitoring Reservasi Tempat Online',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: store.reservations.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: Text('Belum ada data reservasi.')),
                )
              : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('Kode')),
                      DataColumn(label: Text('Pemesan')),
                      DataColumn(label: Text('Jadwal')),
                      DataColumn(label: Text('Meja / Pax')),
                      DataColumn(label: Text('Status Bayar')),
                      DataColumn(label: Text('Dibayar')),
                      DataColumn(label: Text('Check-in')),
                    ],
                    rows: store.reservations.map((r) {
                      return DataRow(
                        cells: [
                          DataCell(
                            Text(
                              r.code,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: CopasColors.amber700,
                              ),
                            ),
                          ),
                          DataCell(Text('${r.name}\n${r.phone}')),
                          DataCell(Text('${r.date} — ${r.time} WIB')),
                          DataCell(Text('${r.table} (${r.pax} Org)')),
                          DataCell(Text(r.status)),
                          DataCell(Text(formatRupiah(r.paidAmount))),
                          DataCell(
                            Text(r.checkedIn ? 'Sudah Check-in' : 'Belum'),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildReports() {
    final today = formatDateKey(DateTime.now());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Laporan Operasional Lengkap',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(
          'Total pemasukan tercatat: ${formatRupiah(store.totalRevenue)} '
          '(Pesanan: ${formatRupiah(store.orderRevenue)}, '
          'Booking: ${formatRupiah(store.bookingRevenue)}).',
          style: TextStyle(fontSize: 13.5, color: Colors.grey.shade700),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            SizedBox(
              width: 340,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.table_view, color: CopasColors.emerald),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Excel 4 Sheet (.xls XML)',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Berisi tab Ringkasan, Pesanan & Pemasukan, Reservasi, dan Stok Bahan Baku. Kompatibel langsung dengan Microsoft Excel.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => _exportDirectly(
                        title: 'Export Excel (.xls XML — 4 Sheet)',
                        filename: 'Laporan_Warung_Copas_$today.xls',
                        content: ExcelExporter.buildExcelXml(store),
                        mimeType: 'application/vnd.ms-excel',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: CopasColors.emerald,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.download),
                      label: const Text('Export Excel (.xls)'),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: 340,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.description_outlined,
                          color: CopasColors.amber700,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'CSV UTF-8 (Excel / Google Sheets)',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Format ringkas dipisahkan koma dengan UTF-8 BOM untuk impor cepat ke Excel atau Google Sheets.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => _exportDirectly(
                        title: 'Export CSV (UTF-8 BOM)',
                        filename: 'Laporan_Warung_Copas_$today.csv',
                        content: ExcelExporter.buildCsv(store),
                        mimeType: 'text/csv',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade900,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.download),
                      label: const Text('Export CSV (.csv)'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _openTableDialog([DiningTable? existing]) {
    String name = existing?.name ?? '';
    String area = existing?.area ?? 'Indoor';
    int? capacity = existing?.capacity ?? 4;
    bool active = existing?.active ?? true;

    const areaOptions = ['Indoor', 'Outdoor', 'VIP'];
    if (!areaOptions.contains(area)) area = 'Indoor';

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Text(existing == null ? 'Tambah Meja Baru' : 'Edit Meja'),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  initialValue: name,
                  decoration: const InputDecoration(
                    labelText: 'Nama Meja',
                    hintText: 'Cth. Meja 02 (Indoor)',
                  ),
                  onChanged: (v) => name = v,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: area,
                  decoration: const InputDecoration(labelText: 'Area'),
                  items: areaOptions
                      .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => area = v);
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: capacity.toString(),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Kapasitas Kursi (Orang)',
                    hintText: 'Cth. 4',
                  ),
                  onChanged: (v) => capacity = int.tryParse(v),
                ),
                if (existing != null) ...[
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Tersedia untuk Order & Booking'),
                    value: active,
                    onChanged: (v) => setModalState(() => active = v),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                final cleanName = name.trim();
                final validCap = capacity;
                if (cleanName.isEmpty || validCap == null || validCap < 1) {
                  showAppToast(
                    ctx,
                    'Mohon isi nama meja dan kapasitas (minimal 1 orang).',
                    isError: true,
                  );
                  return;
                }

                final duplicate = store.tables.any(
                  (t) =>
                      t.id != existing?.id &&
                      t.name.toLowerCase() == cleanName.toLowerCase(),
                );
                if (duplicate) {
                  showAppToast(
                    ctx,
                    'Nama meja "$cleanName" sudah ada. Gunakan nama lain.',
                    isError: true,
                  );
                  return;
                }

                if (existing == null) {
                  store.addTable(
                    name: cleanName,
                    area: area,
                    capacity: validCap,
                  );
                  Navigator.pop(ctx);
                  showAppToast(
                    context,
                    'Meja $cleanName berhasil ditambahkan.',
                  );
                } else {
                  final ok = store.updateTable(
                    id: existing.id,
                    name: cleanName,
                    area: area,
                    capacity: validCap,
                    active: active,
                  );
                  if (!ok) {
                    showAppToast(
                      ctx,
                      'Sisakan minimal 1 meja aktif agar pesanan/booking tetap berjalan.',
                      isError: true,
                    );
                    return;
                  }
                  Navigator.pop(ctx);
                  showAppToast(context, 'Meja $cleanName berhasil diperbarui.');
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: CopasColors.amber600,
                foregroundColor: Colors.white,
              ),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTableManagement() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 10,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Manajemen Meja & Kapasitas',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Tambah, ubah kapasitas, nonaktifkan, atau kurangi jumlah meja.',
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: store.tables.length <= 1
                      ? null
                      : () {
                          final removed = store.removeLastTable();
                          if (removed == null) {
                            showAppToast(
                              context,
                              'Sisakan minimal 1 meja aktif.',
                              isError: true,
                            );
                          } else {
                            showAppToast(
                              context,
                              'Jumlah meja dikurangi (${removed.name} dihapus).',
                              isInfo: true,
                            );
                          }
                        },
                  icon: const Icon(Icons.remove, size: 16),
                  label: const Text('Kurangi 1 Meja'),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    final created = store.addQuickTable();
                    showAppToast(
                      context,
                      'Meja baru ditambahkan: ${created.name}.',
                    );
                  },
                  icon: const Icon(Icons.add_circle_outline, size: 16),
                  label: const Text('Tambah Cepat'),
                ),
                ElevatedButton.icon(
                  onPressed: () => _openTableDialog(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CopasColors.amber600,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('Tambah Meja'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (_, constraints) {
            final cols = constraints.maxWidth >= 700 ? 3 : 1;
            const spacing = 14.0;
            final cardWidth =
                (constraints.maxWidth - (spacing * (cols - 1))) / cols;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                SizedBox(
                  width: cardWidth,
                  child: _metricCard(
                    'Total Meja Terdaftar',
                    '${store.tables.length} Meja',
                    'Seluruh meja di sistem',
                    CopasColors.amber700,
                  ),
                ),
                SizedBox(
                  width: cardWidth,
                  child: _metricCard(
                    'Meja Aktif',
                    '${store.activeTables.length} Meja',
                    'Tampil di dropdown order & booking',
                    CopasColors.emerald,
                  ),
                ),
                SizedBox(
                  width: cardWidth,
                  child: _metricCard(
                    'Total Kapasitas Aktif',
                    '${store.totalTableCapacity} Orang',
                    'Akumulasi kursi meja aktif',
                    Colors.blue.shade700,
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 18),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('ID / Nama Meja')),
                DataColumn(label: Text('Area')),
                DataColumn(label: Text('Kapasitas')),
                DataColumn(label: Text('Status')),
                DataColumn(label: Text('Aksi')),
              ],
              rows: store.tables.map((t) {
                return DataRow(
                  cells: [
                    DataCell(
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            t.id,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    DataCell(Text(t.area)),
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Kurangi Kapasitas',
                            onPressed: t.capacity <= 1
                                ? null
                                : () => store.adjustTableCapacity(t.id, -1),
                            icon: const Icon(
                              Icons.remove_circle_outline,
                              size: 18,
                            ),
                          ),
                          Text(
                            '${t.capacity} Org',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          IconButton(
                            tooltip: 'Tambah Kapasitas',
                            onPressed: () => store.adjustTableCapacity(t.id, 1),
                            icon: const Icon(
                              Icons.add_circle_outline,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Switch(
                            value: t.active,
                            onChanged: (_) {
                              final ok = store.toggleTableActive(t.id);
                              if (!ok) {
                                showAppToast(
                                  context,
                                  'Sisakan minimal 1 meja aktif.',
                                  isError: true,
                                );
                              } else {
                                showAppToast(
                                  context,
                                  '${t.name} diubah ke ${t.active ? 'Aktif' : 'Nonaktif'}.',
                                  isInfo: true,
                                );
                              }
                            },
                          ),
                          Text(
                            t.active ? 'Aktif' : 'Nonaktif',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: t.active
                                  ? CopasColors.emerald
                                  : Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Edit Meja',
                            onPressed: () => _openTableDialog(t),
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: Colors.blue,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Hapus Meja',
                            onPressed: store.tables.length <= 1
                                ? null
                                : () {
                                    final ok = store.removeTable(t.id);
                                    if (!ok) {
                                      showAppToast(
                                        context,
                                        'Sisakan minimal 1 meja aktif.',
                                        isError: true,
                                      );
                                    } else {
                                      showAppToast(
                                        context,
                                        'Meja ${t.name} dihapus.',
                                        isInfo: true,
                                      );
                                    }
                                  },
                            icon: Icon(
                              Icons.delete_outline,
                              color: store.tables.length <= 1
                                  ? Colors.grey
                                  : CopasColors.danger,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboard();
      case 1:
        return _buildMenuManagement();
      case 2:
        return _buildUsersManagement();
      case 3:
        return AdminPresensiMonitoringView(store: store);
      case 4:
        return _buildInventoryMonitoring();
      case 5:
        return _buildReservationMonitoring();
      case 6:
        return _buildReports();
      case 7:
        return _buildTableManagement();
      default:
        return _buildDashboard();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ErpAppShell(
      store: store,
      authService: widget.authService,
      navItems: _navItems,
      selectedIndex: _selectedIndex,
      onSelectIndex: (i) => setState(() => _selectedIndex = i),
      body: _buildBody(),
    );
  }
}