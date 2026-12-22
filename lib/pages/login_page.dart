import 'package:flutter/material.dart';
import '../models/erp_models.dart';
import '../services/auth_service.dart';
import '../state/erp_store.dart';
import '../utils/formatters.dart';

class LoginPage extends StatefulWidget {
  final ErpStore store;
  final AuthService authService;

  const LoginPage({
    super.key,
    required this.store,
    required this.authService,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  UserRole _selectedRole = UserRole.admin;
  Employee? _selectedAccount;

  @override
  void initState() {
    super.initState();
    _syncDefaultAccount();
  }

  void _syncDefaultAccount() {
    final accounts = widget.authService.accountsForRole(_selectedRole);
    _selectedAccount = accounts.isNotEmpty ? accounts.first : null;
  }

  @override
  Widget build(BuildContext context) {
    final accounts = widget.authService.accountsForRole(_selectedRole);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              CopasColors.brown900,
              CopasColors.brown850,
              Color(0xFF78350F),
            ],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                      color: Color.fromRGBO(0, 0, 0, 0.25),
                      blurRadius: 30,
                      offset: Offset(0, 14),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 30,
                        horizontal: 24,
                      ),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            CopasColors.amber700,
                            CopasColors.amber600,
                          ],
                        ),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: const Color.fromRGBO(255, 255, 255, 0.14),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: const Color.fromRGBO(255, 255, 255, 0.25),
                              ),
                            ),
                            child: const Icon(
                              Icons.local_cafe_rounded,
                              size: 32,
                              color: Color(0xFFFDE68A),
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'COPAS ERP',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.5,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Sistem Manajemen Operasional Warung Copas',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFFFEF3C7),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'PILIH ROLE AKSES SISTEM',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<UserRole>(
                            value: _selectedRole,
                            isExpanded: true,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.grey.shade50,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            items: widget.authService.availableRoles
                                .map(
                                  (r) => DropdownMenuItem(
                                    value: r,
                                    child: Text(
                                      r.dropdownLabel,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (role) {
                              if (role == null) return;
                              setState(() {
                                _selectedRole = role;
                                _syncDefaultAccount();
                              });
                            },
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'AKUN PENGGUNA (SINKRON DATA KARYAWAN)',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          if (accounts.isEmpty)
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF2F2),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFFECACA),
                                ),
                              ),
                              child: const Text(
                                'Belum ada pegawai aktif untuk role ini.',
                                style: TextStyle(
                                  color: CopasColors.danger,
                                  fontSize: 12.5,
                                ),
                              ),
                            )
                          else
                            DropdownButtonFormField<Employee>(
                              value: accounts.contains(_selectedAccount)
                                  ? _selectedAccount
                                  : accounts.first,
                              isExpanded: true,
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: Colors.grey.shade50,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              items: accounts
                                  .map(
                                    (emp) => DropdownMenuItem(
                                      value: emp,
                                      child: Text(
                                        '${emp.name} (${emp.shift})',
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (emp) {
                                setState(() => _selectedAccount = emp);
                              },
                            ),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: () {
                              final ok = widget.authService.login(
                                role: _selectedRole,
                                account: _selectedAccount,
                              );
                              if (!ok) {
                                showAppToast(
                                  context,
                                  'Pilih akun pengguna yang aktif terlebih dahulu.',
                                  isError: true,
                                );
                                return;
                              }
                              showAppToast(
                                context,
                                'Berhasil masuk sebagai ${_selectedRole.title}',
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: CopasColors.amber600,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(Icons.login),
                            label: const Text(
                              'Masuk ke Sistem ERP',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'Warung Copas Integration Platform v3.0',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}