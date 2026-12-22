import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/erp_models.dart';
import '../services/auth_service.dart';
import '../state/erp_store.dart';
import '../utils/formatters.dart';
import '../widgets/app_shell.dart';
import 'presensi_page.dart';

class DapurPage extends StatefulWidget {
  final ErpStore store;
  final AuthService authService;

  const DapurPage({
    super.key,
    required this.store,
    required this.authService,
  });

  @override
  State<DapurPage> createState() => _DapurPageState();
}

class _DapurPageState extends State<DapurPage> {
  int _selectedIndex = 0;

  static const _navItems = [
    ErpNavItem(icon: Icons.local_fire_department, label: 'Pesanan Masuk Dapur'),
    ErpNavItem(icon: Icons.inventory_outlined, label: 'Manajemen Bahan Baku'),
    ErpNavItem(icon: Icons.local_shipping_outlined, label: 'Data Supplier'),
    ErpNavItem(icon: Icons.fingerprint, label: 'Presensi Karyawan'),
  ];

  ErpStore get store => widget.store;

  Widget _kanbanColumn({
    required String title,
    required IconData icon,
    required Color accent,
    required Color cardBg,
    required Color cardBorder,
    required List<OrderItem> items,
    required String? actionLabel,
    required String? nextStatus,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: accent),
              const SizedBox(width: 8),
              Text(
                '$title (${items.length})',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            Text(
              'Tidak ada pesanan.',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
            )
          else
            ...items.map((o) {
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          o.id,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.black54,
                          ),
                        ),
                        Text(
                          o.time,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${o.table} (${o.customer})',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(o.itemsSummary, style: const TextStyle(fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(
                      'Pembayaran: ${o.paymentStatus}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: o.isPaid
                            ? CopasColors.emerald
                            : CopasColors.amber700,
                      ),
                    ),
                    if (actionLabel != null && nextStatus != null) ...[
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            store.updateKitchenStatus(o.id, nextStatus);
                            showAppToast(
                              context,
                              'Status ${o.id} diubah menjadi $nextStatus.',
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: accent,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                          ),
                          child: Text(
                            actionLabel,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildPesananDapur() {
    final waiting =
        store.orders.where((o) => o.kitchenStatus == 'Menunggu').toList();
    final processing =
        store.orders.where((o) => o.kitchenStatus == 'Diproses').toList();
    final ready =
        store.orders.where((o) => o.kitchenStatus == 'Siap Saji').toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Pesanan Masuk Dapur',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          'Terima pesanan dan perbarui status pembuatan menu secara real-time.',
          style: TextStyle(fontSize: 13.5, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (_, constraints) {
            final c1 = _kanbanColumn(
              title: 'Menunggu',
              icon: Icons.schedule,
              accent: CopasColors.amber600,
              cardBg: const Color(0xFFFFFBEB),
              cardBorder: const Color(0xFFFDE68A),
              items: waiting,
              actionLabel: 'Mulai Diproses',
              nextStatus: 'Diproses',
            );
            final c2 = _kanbanColumn(
              title: 'Sedang Diproses',
              icon: Icons.local_fire_department,
              accent: Colors.blue.shade700,
              cardBg: const Color(0xFFEFF6FF),
              cardBorder: const Color(0xFFBFDBFE),
              items: processing,
              actionLabel: 'Tandai Siap Saji',
              nextStatus: 'Siap Saji',
            );
            final c3 = _kanbanColumn(
              title: 'Siap Saji',
              icon: Icons.check_circle_outline,
              accent: CopasColors.emerald,
              cardBg: const Color(0xFFECFDF5),
              cardBorder: const Color(0xFFA7F3D0),
              items: ready,
              actionLabel: null,
              nextStatus: null,
            );

            if (constraints.maxWidth >= 880) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: c1),
                  const SizedBox(width: 14),
                  Expanded(child: c2),
                  const SizedBox(width: 14),
                  Expanded(child: c3),
                ],
              );
            }
            return Column(
              children: [
                c1,
                const SizedBox(height: 14),
                c2,
                const SizedBox(height: 14),
                c3,
              ],
            );
          },
        ),
      ],
    );
  }

  void _openUpdateStockDialog(Ingredient ing) {
    String stockText = ing.stock.toString();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Update Stok ${ing.name}'),
        content: TextFormField(
          initialValue: stockText,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: 'Stok Baru (${ing.unit})'),
          onChanged: (v) => stockText = v,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              store.updateIngredientStock(
                code: ing.code,
                stock: int.tryParse(stockText.trim()) ?? ing.stock,
                minStock: ing.minStock,
              );
              Navigator.pop(ctx);
              showAppToast(context, 'Stok ${ing.name} diperbarui.');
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

  Widget _buildBahanBaku() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Manajemen Bahan Baku & Stok Dapur',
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
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Bahan Baku')),
                DataColumn(label: Text('Stok')),
                DataColumn(label: Text('Batas Min')),
                DataColumn(label: Text('Supplier')),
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
                          color:
                              i.isLow ? CopasColors.danger : Colors.black87,
                        ),
                      ),
                    ),
                    DataCell(Text('${i.minStock} ${i.unit}')),
                    DataCell(Text(i.supplier)),
                    DataCell(
                      TextButton.icon(
                        onPressed: () => _openUpdateStockDialog(i),
                        icon: const Icon(Icons.edit, size: 15),
                        label: const Text('Update Stok'),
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

  Widget _buildSupplier() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Data Supplier & Pemesanan Bahan',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          'Daftar supplier terhubung langsung dengan data bahan baku.',
          style: TextStyle(fontSize: 13.5, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 16),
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
                DataColumn(label: Text('Supplier')),
                DataColumn(label: Text('Komoditas')),
                DataColumn(label: Text('WhatsApp')),
                DataColumn(label: Text('Aksi')),
              ],
              rows: store.ingredients.map((i) {
                return DataRow(
                  cells: [
                    DataCell(
                      Text(
                        i.supplier,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataCell(Text(i.name)),
                    DataCell(Text(i.phone)),
                    DataCell(
                      ElevatedButton.icon(
                        onPressed: () {
                          final url =
                              'https://wa.me/${i.phone}?text=Halo%20${Uri.encodeComponent(i.supplier)},%20kami%20ingin%20memesan%20${Uri.encodeComponent(i.name)}.';
                          Clipboard.setData(ClipboardData(text: url));
                          showAppToast(
                            context,
                            'Link WA ke ${i.supplier} disalin.',
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFFBEB),
                          foregroundColor: CopasColors.amber700,
                          elevation: 0,
                        ),
                        icon: const Icon(Icons.chat, size: 15),
                        label: const Text('Pesan Bahan'),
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
        return _buildPesananDapur();
      case 1:
        return _buildBahanBaku();
      case 2:
        return _buildSupplier();
      case 3:
        return PresensiPage(store: store);
      default:
        return _buildPesananDapur();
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