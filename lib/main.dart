import 'package:flutter/material.dart';

import 'models/erp_models.dart';
import 'pages/admin_page.dart';
import 'pages/dapur_page.dart';
import 'pages/kasir_page.dart';
import 'pages/login_page.dart';
import 'pages/pelanggan_page.dart';
import 'pages/pelayan_page.dart';
import 'services/auth_service.dart';
import 'state/erp_store.dart';
import 'utils/formatters.dart';

void main() {
  runApp(const CopasErpApp());
}

class CopasErpApp extends StatefulWidget {
  const CopasErpApp({super.key});

  @override
  State<CopasErpApp> createState() => _CopasErpAppState();
}

class _CopasErpAppState extends State<CopasErpApp> {
  late final ErpStore _store;
  late final AuthService _authService;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _store = ErpStore();
    _authService = AuthService(_store);
    _initStore();
  }

  Future<void> _initStore() async {
    await _store.loadFromStorage();
    if (mounted) {
      setState(() => _ready = true);
    }
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  Widget _buildActivePage() {
    final role = _store.currentRole;
    if (role == null) {
      return LoginPage(store: _store, authService: _authService);
    }

    switch (role) {
      case UserRole.admin:
        return AdminPage(store: _store, authService: _authService);
      case UserRole.kasir:
        return KasirPage(store: _store, authService: _authService);
      case UserRole.pelayan:
        return PelayanPage(store: _store, authService: _authService);
      case UserRole.dapur:
        return DapurPage(store: _store, authService: _authService);
      case UserRole.pelanggan:
        return PelangganPage(store: _store, authService: _authService);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'COPAS ERP — Warung Copas',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const _NoOverscrollBehavior(),
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: CopasColors.amber600),
        scaffoldBackgroundColor: CopasColors.surface,
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
        ),
      ),
      home: !_ready
          ? const Scaffold(
              body: Center(
                child: CircularProgressIndicator(color: CopasColors.amber600),
              ),
            )
          : AnimatedBuilder(
              animation: _store,
              builder: (_, __) => _buildActivePage(),
            ),
    );
  }
}

class _NoOverscrollBehavior extends MaterialScrollBehavior {
  const _NoOverscrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const ClampingScrollPhysics();
  }
}
