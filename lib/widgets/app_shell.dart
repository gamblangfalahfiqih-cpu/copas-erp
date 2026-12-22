import 'package:flutter/material.dart';
import '../models/erp_models.dart';
import '../services/auth_service.dart';
import '../state/erp_store.dart';
import '../utils/formatters.dart';

class ErpNavItem {
  final IconData icon;
  final String label;

  const ErpNavItem({required this.icon, required this.label});
}

class ErpAppShell extends StatelessWidget {
  final ErpStore store;
  final AuthService authService;
  final List<ErpNavItem> navItems;
  final int selectedIndex;
  final ValueChanged<int> onSelectIndex;
  final Widget body;

  const ErpAppShell({
    super.key,
    required this.store,
    required this.authService,
    required this.navItems,
    required this.selectedIndex,
    required this.onSelectIndex,
    required this.body,
  });

  Widget _buildSidebarContent(BuildContext context, {required bool isDrawer}) {
    return Container(
      width: 248,
      color: Colors.white,
      child: ListView.separated(
        padding: const EdgeInsets.all(14),
        itemCount: navItems.length,
        separatorBuilder: (_, __) => const SizedBox(height: 4),
        itemBuilder: (_, index) {
          final item = navItems[index];
          final active = index == selectedIndex;
          return Material(
            color: active ? const Color(0xFFFFFBEB) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                onSelectIndex(index);
                if (isDrawer) Navigator.of(context).pop();
              },
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Icon(
                      item.icon,
                      size: 20,
                      color:
                          active ? CopasColors.amber700 : Colors.grey.shade600,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight:
                              active ? FontWeight.w700 : FontWeight.w500,
                          color: active
                              ? CopasColors.amber700
                              : Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 900;
    final roleTitle = store.currentRole?.title ?? '-';

    return Scaffold(
      backgroundColor: CopasColors.surface,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: CopasColors.brown900,
        elevation: 0.6,
        titleSpacing: isWide ? 20 : 8,
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.local_cafe_rounded,
                color: CopasColors.amber700,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'COPAS ',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: CopasColors.amber700,
                fontSize: 17,
              ),
            ),
            const Text(
              'ERP',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: CopasColors.amber600,
                fontSize: 17,
              ),
            ),
            if (isWide) ...[
              const SizedBox(width: 16),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Text(
                  'Role: $roleTitle',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: CopasColors.amber700,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (isWide)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    store.currentUserName,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF374151),
                    ),
                  ),
                  Text(
                    store.currentUserTitle,
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              onPressed: () {
                authService.logout();
                showAppToast(context, 'Sesi ERP diakhiri.', isInfo: true);
              },
              style: TextButton.styleFrom(
                backgroundColor: Colors.grey.shade100,
                foregroundColor: Colors.grey.shade800,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.power_settings_new, size: 18),
              label: Text(isWide ? 'Keluar' : ''),
            ),
          ),
        ],
      ),
      drawer: isWide
          ? null
          : Drawer(
              child: SafeArea(
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      color: const Color(0xFFFFFBEB),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            store.currentUserName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: CopasColors.brown900,
                            ),
                          ),
                          Text(
                            roleTitle,
                            style: const TextStyle(
                              fontSize: 12,
                              color: CopasColors.amber700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: _buildSidebarContent(context, isDrawer: true),
                    ),
                  ],
                ),
              ),
            ),
      body: isWide
          ? Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    border: Border(
                      right: BorderSide(color: Colors.grey.shade200),
                    ),
                  ),
                  child: _buildSidebarContent(context, isDrawer: false),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: body,
                  ),
                ),
              ],
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: body,
            ),
    );
  }
}