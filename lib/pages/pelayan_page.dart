import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../state/erp_store.dart';
import '../utils/formatters.dart';
import '../widgets/app_shell.dart';
import '../widgets/menu_order_section.dart';
import 'presensi_page.dart';

class PelayanPage extends StatefulWidget {
  final ErpStore store;
  final AuthService authService;

  const PelayanPage({
    super.key,
    required this.store,
    required this.authService,
  });

  @override
  State<PelayanPage> createState() => _PelayanPageState();
}

class _PelayanPageState extends State<PelayanPage> {
  int _selectedIndex = 0;

  static const _navItems = [
    ErpNavItem(icon: Icons.add_shopping_cart, label: 'Buat Pesanan Baru'),
    ErpNavItem(icon: Icons.checklist_rounded, label: 'Status Pesanan Meja'),
    ErpNavItem(icon: Icons.fingerprint, label: 'Presensi Karyawan'),
  ];

  ErpStore get store => widget.store;

  Widget _buildMonitoring() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Monitoring Status Pesanan Meja',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          'Menandai disajikan tidak menghapus tagihan di Kasir bila belum dibayar.',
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
          child: store.orders.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: Text('Belum ada pesanan.')),
                )
              : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('ID')),
                      DataColumn(label: Text('Meja / Pelanggan')),
                      DataColumn(label: Text('Menu')),
                      DataColumn(label: Text('Status Dapur')),
                      DataColumn(label: Text('Status Bayar')),
                      DataColumn(label: Text('Aksi')),
                    ],
                    rows: store.orders.map((o) {
                      return DataRow(
                        cells: [
                          DataCell(Text(
                            o.id,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          )),
                          DataCell(Text('${o.table}\n${o.customer}')),
                          DataCell(
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 200),
                              child: Text(
                                o.itemsSummary,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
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
                                if (o.kitchenStatus == 'Siap Saji')
                                  ElevatedButton(
                                    onPressed: () {
                                      store.markOrderServed(o.id);
                                      showAppToast(
                                        context,
                                        'Pesanan ${o.id} ditandai disajikan.',
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: CopasColors.emerald,
                                      foregroundColor: Colors.white,
                                    ),
                                    child: const Text('Tandai Disajikan'),
                                  )
                                else
                                  Text(
                                    o.kitchenStatus,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                                const SizedBox(width: 6),
                                if (!o.isPaid)
                                  TextButton(
                                    onPressed: () {
                                      store.cancelOrder(o.id);
                                      showAppToast(
                                        context,
                                        'Pesanan ${o.id} dibatalkan.',
                                        isError: true,
                                      );
                                    },
                                    child: const Text(
                                      'Batal',
                                      style:
                                          TextStyle(color: CopasColors.danger),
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
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Buat Pesanan Pelanggan (Waiter)',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Pilih menu, atur jumlah, dan kirim pesanan ke dapur.',
              style: TextStyle(fontSize: 13.5, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 18),
            MenuOrderSection(
              store: store,
              cartTitle: 'Keranjang Meja',
              customerHint: 'Nama Pemesan',
              onOrderSubmitted: () => setState(() => _selectedIndex = 1),
            ),
          ],
        );
      case 1:
        return _buildMonitoring();
      case 2:
        return PresensiPage(store: store);
      default:
        return _buildMonitoring();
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