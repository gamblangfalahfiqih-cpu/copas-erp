import 'package:flutter/material.dart';
import '../state/erp_store.dart';
import '../utils/formatters.dart';

class MenuOrderSection extends StatefulWidget {
  final ErpStore store;
  final String cartTitle;
  final String customerHint;
  final VoidCallback onOrderSubmitted;

  const MenuOrderSection({
    super.key,
    required this.store,
    required this.cartTitle,
    required this.customerHint,
    required this.onOrderSubmitted,
  });

  @override
  State<MenuOrderSection> createState() => _MenuOrderSectionState();
}

class _MenuOrderSectionState extends State<MenuOrderSection> {
  String? _selectedTable;
  final TextEditingController _customerCtrl = TextEditingController();

  @override
  void dispose() {
    _customerCtrl.dispose();
    super.dispose();
  }

  Widget _buildMenuGrid(bool isWide) {
    final menus = widget.store.menus;
    return Wrap(
      spacing: 14,
      runSpacing: 14,
      children: menus.map((menu) {
        return SizedBox(
          width: isWide ? 290 : double.infinity,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    menu.imageUrl,
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 64,
                      height: 64,
                      color: const Color(0xFFFEF3C7),
                      child: const Icon(
                        Icons.fastfood,
                        color: CopasColors.amber700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        menu.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        formatRupiah(menu.price),
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: CopasColors.amber700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton.icon(
                        onPressed: () {
                          widget.store.addToCart(menu);
                          showAppToast(
                            context,
                            '${menu.name} ditambahkan ke keranjang.',
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFFBEB),
                          foregroundColor: CopasColors.amber700,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: const Icon(Icons.add, size: 15),
                        label: const Text(
                          'Tambah',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCartCard() {
    final store = widget.store;
    final tableOptions = store.activeTables;
    final effectiveTable = tableOptions.any((t) => t.name == _selectedTable)
        ? _selectedTable
        : (tableOptions.isNotEmpty ? tableOptions.first.name : null);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.cartTitle,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
          ),
          const SizedBox(height: 14),
          const Text(
            'NOMOR MEJA / AREA',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            value: effectiveTable,
            isExpanded: true,
            hint: const Text('Belum ada meja aktif'),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.grey.shade50,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
            items: tableOptions
                .map(
                  (t) => DropdownMenuItem(
                    value: t.name,
                    child: Text(
                      t.name,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: tableOptions.isEmpty
                ? null
                : (v) {
                    if (v != null) setState(() => _selectedTable = v);
                  },
          ),
          const SizedBox(height: 12),
          const Text(
            'NAMA PELANGGAN',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _customerCtrl,
            decoration: InputDecoration(
              hintText: widget.customerHint,
              filled: true,
              fillColor: Colors.grey.shade50,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
          ),
          const Divider(height: 24),
          if (store.activeCart.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'Keranjang kosong',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.5, color: Colors.grey.shade400),
              ),
            )
          else
            ...List.generate(store.activeCart.length, (idx) {
              final item = store.activeCart[idx];
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.menu.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 12.5,
                            ),
                          ),
                          Text(
                            formatRupiah(item.subtotal),
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: CopasColors.amber700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => store.changeCartQty(idx, -1),
                      icon: const Icon(Icons.remove_circle_outline, size: 18),
                      visualDensity: VisualDensity.compact,
                    ),
                    Text(
                      '${item.qty}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      onPressed: () => store.changeCartQty(idx, 1),
                      icon: const Icon(
                        Icons.add_circle_outline,
                        size: 18,
                        color: CopasColors.amber700,
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                    IconButton(
                      onPressed: () => store.removeCartItem(idx),
                      icon: const Icon(
                        Icons.delete_outline,
                        size: 18,
                        color: CopasColors.danger,
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              );
            }),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              Text(
                formatRupiah(store.cartTotal),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: CopasColors.amber700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              if (effectiveTable == null) {
                showAppToast(
                  context,
                  'Saat ini belum ada meja aktif yang tersedia.',
                  isError: true,
                );
                return;
              }
              final ord = store.submitOrder(
                table: effectiveTable,
                customer: _customerCtrl.text,
              );
              if (ord == null) {
                showAppToast(
                  context,
                  'Keranjang pesanan masih kosong.',
                  isError: true,
                );
                return;
              }
              _customerCtrl.clear();
              showAppToast(
                context,
                'Pesanan ${ord.id} berhasil dikirim ke Dapur!',
              );
              widget.onOrderSubmitted();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: CopasColors.amber600,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Kirim Pesanan ke Dapur',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, constraints) {
        final isWide = constraints.maxWidth >= 820;
        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: _buildMenuGrid(true)),
              const SizedBox(width: 20),
              SizedBox(width: 320, child: _buildCartCard()),
            ],
          );
        }
        return Column(
          children: [
            _buildMenuGrid(false),
            const SizedBox(height: 20),
            _buildCartCard(),
          ],
        );
      },
    );
  }
}