import 'package:flutter/material.dart';
import '../models/erp_models.dart';
import '../services/auth_service.dart';
import '../state/erp_store.dart';
import '../utils/formatters.dart';
import '../widgets/app_shell.dart';
import '../widgets/receipt_dialog.dart';
import 'presensi_page.dart';

class KasirPage extends StatefulWidget {
  final ErpStore store;
  final AuthService authService;

  const KasirPage({
    super.key,
    required this.store,
    required this.authService,
  });

  @override
  State<KasirPage> createState() => _KasirPageState();
}

class _KasirPageState extends State<KasirPage> {
  int _selectedIndex = 0;

  static const _navItems = [
    ErpNavItem(icon: Icons.point_of_sale, label: 'Manajemen Transaksi'),
    ErpNavItem(icon: Icons.event_note, label: 'Konfirmasi Booking'),
    ErpNavItem(icon: Icons.fingerprint, label: 'Presensi Karyawan'),
  ];

  ErpStore get store => widget.store;

  void _openOrderPaymentModal(OrderItem order) {
    String selectedMethod = '';
    String cashInput = '';

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Text(
            'Pilih Metode Pembayaran',
            textAlign: TextAlign.center,
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Tagihan untuk ${order.id} (${order.customer})'),
                  const SizedBox(height: 6),
                  Text(
                    formatRupiah(order.total),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: CopasColors.amber700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      OutlinedButton(
                        onPressed: () =>
                            setModalState(() => selectedMethod = 'Tunai'),
                        child: const Text('Tunai'),
                      ),
                      OutlinedButton(
                        onPressed: () =>
                            setModalState(() => selectedMethod = 'QRIS'),
                        child: const Text('QRIS'),
                      ),
                      OutlinedButton(
                        onPressed: () =>
                            setModalState(() => selectedMethod = 'Transfer'),
                        child: const Text('Transfer Bank'),
                      ),
                    ],
                  ),
                  if (selectedMethod.isNotEmpty) const Divider(height: 24),
                  if (selectedMethod == 'Tunai') ...[
                    TextFormField(
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Uang Diterima (Rp)',
                        hintText: 'Cth. 50000',
                      ),
                      onChanged: (v) => cashInput = v,
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          final given = int.tryParse(cashInput.trim());
                          if (given == null || given < order.total) {
                            showAppToast(
                              ctx,
                              'Uang tunai kurang dari total tagihan!',
                              isError: true,
                            );
                            return;
                          }
                          final change = given - order.total;
                          final method =
                              'Tunai (Kembalian: ${formatRupiah(change)})';
                          store.payOrder(order.id, method);
                          Navigator.pop(ctx);
                          showReceiptDialog(
                            context,
                            code: order.id,
                            customer: order.customer,
                            type: 'Pembayaran Pesanan',
                            method: method,
                            amount: order.total,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: CopasColors.emerald,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Selesaikan & Cetak Struk'),
                      ),
                    ),
                  ],
                  if (selectedMethod == 'QRIS') ...[
                    const Text(
                      'Scan QRIS menggunakan GoPay, OVO, DANA, atau M-Banking:',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        border: Border.all(color: CopasColors.amber500),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Image.network(
                        'https://api.qrserver.com/v1/create-qr-code/?size=160x160&data=COPAS-ERP-PAYMENT-${order.id}-${order.total}',
                        width: 150,
                        height: 150,
                        errorBuilder: (_, __, ___) => const SizedBox(
                          width: 150,
                          height: 150,
                          child: Icon(Icons.qr_code_2, size: 110),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'NMID: ID102938475692 - Warung Copas',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: CopasColors.amber700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          store.payOrder(order.id, 'QRIS');
                          Navigator.pop(ctx);
                          showReceiptDialog(
                            context,
                            code: order.id,
                            customer: order.customer,
                            type: 'Pembayaran Pesanan',
                            method: 'QRIS',
                            amount: order.total,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: CopasColors.amber600,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Konfirmasi Pembayaran QRIS'),
                      ),
                    ),
                  ],
                  if (selectedMethod == 'Transfer') ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Transfer ke Rekening Warung Copas:',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 4),
                          Text('Bank BCA: 1234-5678-90 (a.n. Warung Copas)'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          store.payOrder(order.id, 'Transfer Bank');
                          Navigator.pop(ctx);
                          showReceiptDialog(
                            context,
                            code: order.id,
                            customer: order.customer,
                            type: 'Pembayaran Pesanan',
                            method: 'Transfer Bank',
                            amount: order.total,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue.shade700,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Konfirmasi Mutasi Masuk'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Tutup'),
            ),
          ],
        ),
      ),
    );
  }

  void _openBookingPaymentModal(Reservation res) {
    final isAlreadyDP = res.paidAmount > 0 && res.remainingAmount > 0;
    final dpAmount = (res.totalBill * 0.5).round();

    String? selectedType;
    int selectedAmount = 0;
    String selectedMethod = '';

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Text(
            isAlreadyDP
                ? 'Pelunasan Sisa Tagihan Reservasi'
                : 'Pilih Jenis Pembayaran Reservasi',
            textAlign: TextAlign.center,
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Kode Booking: ${res.code} (${res.name})'),
                  const SizedBox(height: 14),
                  if (isAlreadyDP)
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => setModalState(() {
                          selectedType = 'Pelunasan';
                          selectedAmount = res.remainingAmount;
                        }),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.all(14),
                          side: const BorderSide(
                            color: CopasColors.emerald,
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          'Pelunasan Sisa (${formatRupiah(res.remainingAmount)})',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: CopasColors.emerald,
                          ),
                        ),
                      ),
                    )
                  else
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => setModalState(() {
                              selectedType = 'DP';
                              selectedAmount = dpAmount;
                            }),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.all(12),
                              side: const BorderSide(
                                color: CopasColors.amber500,
                              ),
                            ),
                            child: Column(
                              children: [
                                const Text('DP 50%',
                                    style: TextStyle(fontSize: 12)),
                                Text(
                                  formatRupiah(dpAmount),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: CopasColors.amber700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => setModalState(() {
                              selectedType = 'Lunas';
                              selectedAmount = res.totalBill;
                            }),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.all(12),
                              side: const BorderSide(
                                color: CopasColors.emerald,
                              ),
                            ),
                            child: Column(
                              children: [
                                const Text('Lunas 100%',
                                    style: TextStyle(fontSize: 12)),
                                Text(
                                  formatRupiah(res.totalBill),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: CopasColors.emerald,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  if (selectedType != null) ...[
                    const Divider(height: 24),
                    Text(
                      'Metode untuk $selectedType (${formatRupiah(selectedAmount)})',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            store.payReservation(
                              code: res.code,
                              type: selectedType!,
                              method: 'Tunai',
                              amount: selectedAmount,
                            );
                            Navigator.pop(ctx);
                            showReceiptDialog(
                              context,
                              code: res.code,
                              customer: res.name,
                              type: selectedType!,
                              method: 'Tunai',
                              amount: selectedAmount,
                            );
                          },
                          child: const Text('Tunai'),
                        ),
                        OutlinedButton(
                          onPressed: () =>
                              setModalState(() => selectedMethod = 'QRIS'),
                          child: const Text('QRIS'),
                        ),
                        OutlinedButton(
                          onPressed: () =>
                              setModalState(() => selectedMethod = 'Transfer'),
                          child: const Text('Transfer'),
                        ),
                      ],
                    ),
                    if (selectedMethod == 'QRIS') ...[
                      const SizedBox(height: 12),
                      Image.network(
                        'https://api.qrserver.com/v1/create-qr-code/?size=140x140&data=BOOKING-${res.code}-$selectedType-$selectedAmount',
                        width: 130,
                        height: 130,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.qr_code_2, size: 100),
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () {
                          store.payReservation(
                            code: res.code,
                            type: selectedType!,
                            method: 'QRIS',
                            amount: selectedAmount,
                          );
                          Navigator.pop(ctx);
                          showReceiptDialog(
                            context,
                            code: res.code,
                            customer: res.name,
                            type: selectedType!,
                            method: 'QRIS',
                            amount: selectedAmount,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: CopasColors.amber600,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Konfirmasi QRIS Sukses'),
                      ),
                    ],
                    if (selectedMethod == 'Transfer') ...[
                      const SizedBox(height: 12),
                      Text(
                        'Transfer BCA 1234-5678-90 a.n. Warung Copas sejumlah ${formatRupiah(selectedAmount)}.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () {
                          store.payReservation(
                            code: res.code,
                            type: selectedType!,
                            method: 'Transfer Bank',
                            amount: selectedAmount,
                          );
                          Navigator.pop(ctx);
                          showReceiptDialog(
                            context,
                            code: res.code,
                            customer: res.name,
                            type: selectedType!,
                            method: 'Transfer Bank',
                            amount: selectedAmount,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue.shade700,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Konfirmasi Mutasi Masuk'),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Tutup'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransaksi() {
    final unpaid = store.unpaidOrders;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Manajemen Transaksi & Pembayaran',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          'Menampilkan semua pesanan yang belum lunas (terpisah dari status dapur).',
          style: TextStyle(fontSize: 13.5, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 18),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: unpaid.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: Text('Tidak ada transaksi belum bayar saat ini.'),
                  ),
                )
              : Column(
                  children: unpaid.map((o) {
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: Colors.grey.shade100),
                        ),
                      ),
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        runSpacing: 10,
                        spacing: 12,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${o.id} • ${o.table} (${o.kitchenStatus})',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '${o.customer} — ${o.itemsSummary}',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              Text(
                                formatRupiah(o.total),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: CopasColors.amber700,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ElevatedButton(
                                onPressed: () => _openOrderPaymentModal(o),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: CopasColors.amber600,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Pilih Pembayaran'),
                              ),
                              const SizedBox(width: 8),
                              OutlinedButton(
                                onPressed: () {
                                  store.cancelOrder(o.id);
                                  showAppToast(
                                    context,
                                    'Pesanan ${o.id} dibatalkan.',
                                    isError: true,
                                  );
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: CopasColors.danger,
                                ),
                                child: const Text('Batalkan'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }

  Widget _buildBooking() {
    final list = store.activeReservations;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Konfirmasi Booking & Pembayaran DP',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          'Antrean booking aktif: ${list.length} tamu. Check-in tidak menghapus catatan DP.',
          style: TextStyle(fontSize: 13.5, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 18),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: list.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: Text('Semua booking sudah lunas atau belum ada antrean.'),
                  ),
                )
              : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('Kode & Pemesan')),
                      DataColumn(label: Text('Jadwal')),
                      DataColumn(label: Text('Meja & Pax')),
                      DataColumn(label: Text('Status Bayar')),
                      DataColumn(label: Text('Check-in')),
                      DataColumn(label: Text('Aksi Kasir')),
                    ],
                    rows: list.map((r) {
                      return DataRow(
                        cells: [
                          DataCell(Text('${r.code}\n${r.name}\n${r.phone}')),
                          DataCell(Text('${r.date}\n${r.time} WIB')),
                          DataCell(Text('${r.table}\n${r.pax} Orang')),
                          DataCell(Text('${r.status}\n${formatRupiah(r.paidAmount)}')),
                          DataCell(
                            Text(
                              r.checkedIn ? 'Sudah Check-in' : 'Belum',
                              style: TextStyle(
                                color: r.checkedIn
                                    ? CopasColors.emerald
                                    : Colors.grey.shade600,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          DataCell(
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ElevatedButton(
                                  onPressed: () => _openBookingPaymentModal(r),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: CopasColors.amber600,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text('Pembayaran'),
                                ),
                                const SizedBox(width: 6),
                                ElevatedButton(
                                  onPressed: r.checkedIn
                                      ? null
                                      : () {
                                          store.checkInReservation(r.code);
                                          showAppToast(
                                            context,
                                            '${r.code} berhasil Check-in.',
                                          );
                                        },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: CopasColors.emerald,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text('Check-in'),
                                ),
                                const SizedBox(width: 6),
                                TextButton(
                                  onPressed: () {
                                    store.cancelReservation(r.code);
                                    showAppToast(
                                      context,
                                      'Reservasi ${r.code} dibatalkan.',
                                      isError: true,
                                    );
                                  },
                                  child: const Text(
                                    'Batal',
                                    style: TextStyle(color: CopasColors.danger),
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
        return _buildTransaksi();
      case 1:
        return _buildBooking();
      case 2:
        return PresensiPage(store: store);
      default:
        return _buildTransaksi();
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