import '../models/erp_models.dart';
import '../state/erp_store.dart';

class AuthService {
  final ErpStore store;

  AuthService(this.store);

  List<UserRole> get availableRoles => UserRole.values;

  /// Mengambil akun sesuai role secara dinamis dari daftar karyawan di ErpStore.
  List<Employee> accountsForRole(UserRole role) {
    if (role == UserRole.pelanggan) {
      return [
        Employee(
          id: 'PUBLIC-GUEST',
          name: 'Pengunjung Umum',
          role: 'Pelanggan',
          shift: 'Publik',
        ),
      ];
    }
    return store.employees
        .where(
          (e) =>
              e.role.toLowerCase() == role.employeeRoleName.toLowerCase() &&
              e.status == 'Aktif',
        )
        .toList();
  }

  bool login({
    required UserRole role,
    required Employee? account,
  }) {
    if (role == UserRole.pelanggan) {
      store.setSession(
        role: role,
        userId: 'PUBLIC-GUEST',
        userName: 'Pengunjung Umum',
        userTitle: role.title,
      );
      return true;
    }

    if (account == null) return false;

    store.setSession(
      role: role,
      userId: account.id,
      userName: account.name,
      userTitle: role.title,
    );
    return true;
  }

  void logout() {
    store.clearSession();
  }
}