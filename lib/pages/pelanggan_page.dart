import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/erp_models.dart';
import '../services/auth_service.dart';
import '../state/erp_store.dart';
import '../utils/formatters.dart';
import '../widgets/app_shell.dart';
import '../widgets/menu_order_section.dart';

class PelangganPage extends StatefulWidget {
  final ErpStore store;
  final AuthService authService;

  const PelangganPage({
    super.key,
    required this.store,
    required this.authService,
  });

  @override
  State<PelangganPage> createState() => _PelangganPageState();
}

class _PelangganPageState extends State<PelangganPage> {
  int _selectedIndex = 0;

  // Booking form controllers
  final _bNameCtrl = TextEditingController();
  final _bPhoneCtrl = TextEditingController();
  final _bPaxCtrl = TextEditingController();
  DateTime _bDate = DateTime.now();
  TimeOfDay _bTime = const TimeOfDay(hour: 19, minute: 0);
  String? _bTable;

  // Status check controller
  final _chkCodeCtrl = TextEditingController();
  Reservation? _foundReservation;

  static const _navItems = [
    ErpNavItem(icon: Icons.storefront, label: 'Informasi & Menu'),
    ErpNavItem(icon: Icons.calendar_month, label: 'Booking Tempat Online'),
    ErpNavItem(icon: Icons.search, label: 'Cek Status Reservasi'),
  ];

  ErpStore get store => widget.store;

  @override
  void dispose() {
    _bNameCtrl.dispose();
    _bPhoneCtrl.dispose();
    _bPaxCtrl.dispose();
    _chkCodeCtrl.dispose();
    super.dispose();
  }

  Widget _buildHome() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              colors: [CopasColors.brown900, Color(0xFF78350F)],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(245, 158, 11, 0.3),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'Warung Copas Publik',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFFDE68A),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Kopi Nikmat, Tempat Nyaman, Harga Bersahabat',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Nikmati suasana santai Warung Copas, pesan menu langsung ke dapur, atau reservasi tempat secara online.',
                style: TextStyle(fontSize: 13.5, color: Color(0xFFFEF3C7)),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () => setState(() => _selectedIndex = 1),
                style: ElevatedButton.styleFrom(
                  backgroundColor: CopasColors.amber500,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 14,
                  ),
                ),
                child: const Text(
                  'Booking Meja Online',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Daftar Menu Warung Copas & Pemesanan Mandiri',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 14),
        MenuOrderSection(
          store: store,
          cartTitle: 'Keranjang Pesanan Anda',
          customerHint: 'Nama Anda',
          onOrderSubmitted: () {},
        ),
      ],
    );
  }

  Widget _buildBookingForm() {
    final timeStr =
        '${_bTime.hour.toString().padLeft(2, '0')}:${_bTime.minute.toString().padLeft(2, '0')}';
    final tableOptions = store.activeTables;
    final effectiveTable = tableOptions.any((t) => t.name == _bTable)
        ? _bTable
        : (tableOptions.isNotEmpty ? tableOptions.first.name : null);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: Column(
          children: [
            const Text(
              'Booking Tempat Online',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Pesan meja Anda di Warung Copas tanpa repot mengantre.',
              style: TextStyle(fontSize: 13.5, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _bNameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nama Lengkap',
                      hintText: 'Cth. Dimas',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _bPhoneCtrl,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(15),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Nomor WhatsApp',
                      hintText: 'Cth. 08123456789',
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _bDate,
                              firstDate: DateTime.now().subtract(
                                const Duration(days: 1),
                              ),
                              lastDate: DateTime.now().add(
                                const Duration(days: 365),
                              ),
                            );
                            if (picked != null) {
                              setState(() => _bDate = picked);
                            }
                          },
                          icon: const Icon(Icons.date_range, size: 17),
                          label: Text(formatDateKey(_bDate)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: _bTime,
                            );
                            if (picked != null) {
                              setState(() => _bTime = picked);
                            }
                          },
                          icon: const Icon(Icons.access_time, size: 17),
                          label: Text('$timeStr WIB'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _bPaxCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(3),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Jumlah Pengunjung',
                      hintText: 'Cth. 3',
                      suffixText: 'Orang',
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: effectiveTable,
                    decoration: const InputDecoration(
                      labelText: 'Pilihan Meja / Area',
                    ),
                    hint: const Text('Belum ada meja aktif'),
                    items: tableOptions
                        .map(
                          (t) => DropdownMenuItem(
                            value: t.name,
                            child: Text('${t.name} (maks ${t.capacity} org)'),
                          ),
                        )
                        .toList(),
                    onChanged: tableOptions.isEmpty
                        ? null
                        : (v) {
                            if (v != null) setState(() => _bTable = v);
                          },
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      final cleanPhone = _bPhoneCtrl.text.replaceAll(
                        RegExp(r'[^0-9]'),
                        '',
                      );
                      final pax = int.tryParse(_bPaxCtrl.text.trim());
                      if (_bNameCtrl.text.trim().isEmpty ||
                          cleanPhone.isEmpty) {
                        showAppToast(
                          context,
                          'Mohon lengkapi nama dan nomor WhatsApp.',
                          isError: true,
                        );
                        return;
                      }
                      if (cleanPhone.length < 10 || cleanPhone.length > 15) {
                        showAppToast(
                          context,
                          'Nomor WhatsApp harus berupa angka 10–15 digit.',
                          isError: true,
                        );
                        return;
                      }
                      if (pax == null || pax < 1) {
                        showAppToast(
                          context,
                          'Jumlah pengunjung harus berupa angka minimal 1 orang.',
                          isError: true,
                        );
                        return;
                      }
                      if (effectiveTable == null) {
                        showAppToast(
                          context,
                          'Saat ini belum ada meja aktif yang tersedia.',
                          isError: true,
                        );
                        return;
                      }
                      final res = store.createReservation(
                        name: _bNameCtrl.text,
                        phone: cleanPhone,
                        date: formatDateKey(_bDate),
                        time: timeStr,
                        pax: pax,
                        table: effectiveTable,
                      );
                      _bNameCtrl.clear();
                      _bPhoneCtrl.clear();
                      _bPaxCtrl.clear();
                      _chkCodeCtrl.text = res.code;
                      setState(() {
                        _foundReservation = res;
                        _selectedIndex = 2;
                      });
                      showAppToast(
                        context,
                        'Booking berhasil! Kode Anda: ${res.code}',
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CopasColors.amber600,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: const Text(
                      'Kirim Permintaan Booking',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckStatus() {
    final res = _foundReservation;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Column(
          children: [
            const Text(
              'Cek Status Reservasi',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Masukkan kode booking untuk melihat status meja Anda.',
              style: TextStyle(fontSize: 13.5, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _chkCodeCtrl,
                          textCapitalization: TextCapitalization.characters,
                          decoration: const InputDecoration(
                            labelText: 'Kode Booking',
                            hintText: 'Cth. COP-8821',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: () {
                          final found = store.findReservation(
                            _chkCodeCtrl.text,
                          );
                          setState(() => _foundReservation = found);
                          if (found == null) {
                            showAppToast(
                              context,
                              'Kode booking tidak ditemukan.',
                              isError: true,
                            );
                          } else {
                            showAppToast(context, 'Data reservasi ditemukan.');
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: CopasColors.amber600,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                        ),
                        child: const Text('Cek'),
                      ),
                    ],
                  ),
                  if (res != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFA7F3D0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Status: ${res.status}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: CopasColors.emerald,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text('Kode: ${res.code}'),
                          Text('Pemesan: ${res.name}'),
                          Text(
                            'Meja: ${res.table} (${res.pax} Orang — ${res.date} ${res.time} WIB)',
                          ),
                          Text(
                            'Total Dibayar: ${formatRupiah(res.paidAmount)}',
                          ),
                          Text(
                            'Check-in: ${res.checkedIn ? 'Sudah Check-in' : 'Belum Check-in'}',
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

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return _buildHome();
      case 1:
        return _buildBookingForm();
      case 2:
        return _buildCheckStatus();
      default:
        return _buildHome();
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