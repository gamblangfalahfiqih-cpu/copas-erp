import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/erp_models.dart';
import '../utils/formatters.dart';
import '../utils/local_storage.dart';

class ErpStore extends ChangeNotifier {
  static const String _storageKey = 'copas_erp_data_v1';

  UserRole? _currentRole;
  String _currentUserId = '';
  String _currentUserName = '';
  String _currentUserTitle = '';

  int _orderSeq = 1;
  int _menuSeq = 5;
  int _empSeq = 6;
  int _ingSeq = 5;
  int _tableSeq = 4;

  final List<DiningTable> tables = [
    DiningTable(
      id: 'TBL-01',
      name: 'Meja 01 (Indoor)',
      area: 'Indoor',
      capacity: 4,
    ),
    DiningTable(
      id: 'TBL-02',
      name: 'Meja 03 (Outdoor)',
      area: 'Outdoor',
      capacity: 4,
    ),
    DiningTable(id: 'TBL-03', name: 'VIP Room', area: 'VIP', capacity: 6),
  ];

  final Random _random = Random();

  bool _isInitialized = false;
  Future<void> _saveChain = Future.value();

  final List<MenuItem> menus = [
    MenuItem(
      id: 1,
      name: 'Kopi Susu Gula Aren',
      category: 'Minuman',
      price: 18000,
      imageUrl: 'https://placehold.co/100x100/f59e0b/ffffff?text=Kopi',
    ),
    MenuItem(
      id: 2,
      name: 'Mie Instan Copas Special',
      category: 'Makanan',
      price: 15000,
      imageUrl: 'https://placehold.co/100x100/ef4444/ffffff?text=Mie',
    ),
    MenuItem(
      id: 3,
      name: 'Roti Bakar Coklat Keju',
      category: 'Snack',
      price: 14000,
      imageUrl: 'https://placehold.co/100x100/10b981/ffffff?text=Roti',
    ),
    MenuItem(
      id: 4,
      name: 'Es Teh Manis Jumbo',
      category: 'Minuman',
      price: 6000,
      imageUrl: 'https://placehold.co/100x100/3b82f6/ffffff?text=Teh',
    ),
  ];

  final List<OrderItem> orders = [];

  final List<Employee> employees = [
    Employee(
      id: 'EMP-01',
      name: 'Ahmad Administrator',
      role: 'Admin',
      shift: 'Shift Pagi (08:00 - 16:00)',
    ),
    Employee(
      id: 'EMP-02',
      name: 'Sinta Kasir',
      role: 'Kasir',
      shift: 'Shift Pagi (08:00 - 16:00)',
    ),
    Employee(
      id: 'EMP-03',
      name: 'Joko Pelayan',
      role: 'Pelayan',
      shift: 'Shift Pagi (08:00 - 16:00)',
    ),
    Employee(
      id: 'EMP-04',
      name: 'Chef Budi',
      role: 'Dapur',
      shift: 'Shift Siang (14:00 - 22:00)',
    ),
    Employee(
      id: 'EMP-05',
      name: 'Dewi Waiter',
      role: 'Pelayan',
      shift: 'Shift Siang (14:00 - 22:00)',
    ),
  ];

  final List<Reservation> reservations = [];

  final List<Ingredient> ingredients = [
    Ingredient(
      code: 'ING-01',
      name: 'Biji Kopi Robusta',
      stock: 12,
      minStock: 5,
      unit: 'Kg',
      supplier: 'PT Kopi Nusantara',
      phone: '6281122334455',
    ),
    Ingredient(
      code: 'ING-02',
      name: 'Susu UHT Full Cream',
      stock: 3,
      minStock: 8,
      unit: 'Liter',
      supplier: 'CV Susu Murni',
      phone: '6282233445566',
    ),
    Ingredient(
      code: 'ING-03',
      name: 'Gula Aren Cair',
      stock: 15,
      minStock: 5,
      unit: 'Liter',
      supplier: 'UD Manis Jaya',
      phone: '6281234567890',
    ),
    Ingredient(
      code: 'ING-04',
      name: 'Mie Instan Goreng',
      stock: 45,
      minStock: 20,
      unit: 'Pcs',
      supplier: 'Toko Berkah',
      phone: '6281298765432',
    ),
  ];

  /// Presensi dipisah per karyawan per tanggal: key = "${employeeId}_${YYYY-MM-DD}"
  final Map<String, AttendanceRecord> _attendanceMap = {};

  final List<CartItem> activeCart = [];

  T? _firstOrNull<T>(Iterable<T> items, bool Function(T) test) {
    for (final item in items) {
      if (test(item)) return item;
    }
    return null;
  }

  List<T> _decodeList<T>(
    dynamic rawList,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (rawList is! List) return [];
    return rawList
        .whereType()
        .map((e) => fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  int _nextSeqFromIds(Iterable<String> ids, int fallback) {
    int maxNum = 0;
    final reg = RegExp(r'(\d+)$');
    for (final id in ids) {
      final match = reg.firstMatch(id);
      if (match != null) {
        final n = int.tryParse(match.group(1)!) ?? 0;
        if (n > maxNum) maxNum = n;
      }
    }
    return maxNum > 0 ? maxNum + 1 : fallback;
  }

  Map<String, dynamic> toJson() {
    final attendanceJson = <String, dynamic>{};
    _attendanceMap.forEach((key, rec) {
      // Jangan ikut menyimpan baris placeholder yang belum presensi
      if (rec.status != 'Belum Presensi') {
        attendanceJson[key] = rec.toJson();
      }
    });

    return {
      'orderSeq': _orderSeq,
      'menuSeq': _menuSeq,
      'empSeq': _empSeq,
      'ingSeq': _ingSeq,
      'menus': menus.map((e) => e.toJson()).toList(),
      'orders': orders.map((e) => e.toJson()).toList(),
      'employees': employees.map((e) => e.toJson()).toList(),
      'reservations': reservations.map((e) => e.toJson()).toList(),
      'ingredients': ingredients.map((e) => e.toJson()).toList(),
      'attendance': attendanceJson,
      'tableSeq': _tableSeq,
      'tables': tables.map((e) => e.toJson()).toList(),
    };
  }

  Future<void> loadFromStorage() async {
    try {
      final raw = await readStorage(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          final data = Map<String, dynamic>.from(decoded);

          if (data.containsKey('menus')) {
            menus
              ..clear()
              ..addAll(_decodeList(data['menus'], MenuItem.fromJson));
          }
          if (data.containsKey('orders')) {
            orders
              ..clear()
              ..addAll(_decodeList(data['orders'], OrderItem.fromJson));
          }
          if (data.containsKey('employees')) {
            employees
              ..clear()
              ..addAll(_decodeList(data['employees'], Employee.fromJson));
          }
          if (data.containsKey('reservations')) {
            reservations
              ..clear()
              ..addAll(_decodeList(data['reservations'], Reservation.fromJson));
          }
          if (data.containsKey('ingredients')) {
            ingredients
              ..clear()
              ..addAll(_decodeList(data['ingredients'], Ingredient.fromJson));
          }

          if (data.containsKey('tables')) {
            final decodedTables = _decodeList(
              data['tables'],
              DiningTable.fromJson,
            );
            if (decodedTables.isNotEmpty) {
              tables
                ..clear()
                ..addAll(decodedTables);
            }
          }

          final rawAtt = data['attendance'];
          if (rawAtt is Map) {
            _attendanceMap.clear();
            rawAtt.forEach((key, value) {
              if (value is Map) {
                final rec = AttendanceRecord.fromJson(
                  Map<String, dynamic>.from(value),
                );
                if (rec.status != 'Belum Presensi') {
                  _attendanceMap[key.toString()] = rec;
                }
              }
            });
          }

          final maxMenuId = menus.fold<int>(0, (m, e) => e.id > m ? e.id : m);
          _menuSeq = (data['menuSeq'] is num)
              ? max((data['menuSeq'] as num).toInt(), maxMenuId + 1)
              : maxMenuId + 1;

          final minOrderSeq = _nextSeqFromIds(orders.map((e) => e.id), 1);
          _orderSeq = (data['orderSeq'] is num)
              ? max((data['orderSeq'] as num).toInt(), minOrderSeq)
              : minOrderSeq;

          final minEmpSeq = _nextSeqFromIds(employees.map((e) => e.id), 6);
          _empSeq = (data['empSeq'] is num)
              ? max((data['empSeq'] as num).toInt(), minEmpSeq)
              : minEmpSeq;

          final minIngSeq = _nextSeqFromIds(ingredients.map((e) => e.code), 5);
          _ingSeq = (data['ingSeq'] is num)
              ? max((data['ingSeq'] as num).toInt(), minIngSeq)
              : minIngSeq;

          final minTableSeq = _nextSeqFromIds(tables.map((e) => e.id), 4);
          _tableSeq = (data['tableSeq'] is num)
              ? max((data['tableSeq'] as num).toInt(), minTableSeq)
              : minTableSeq;
        }
      }
    } catch (e) {
      debugPrint('Gagal membaca data tersimpan: $e');
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
  }

  void _persist() {
    if (!_isInitialized) return;
    final encoded = jsonEncode(toJson());
    _saveChain = _saveChain.then((_) async {
      try {
        await writeStorage(_storageKey, encoded);
      } catch (e) {
        debugPrint('Gagal menyimpan data ERP: $e');
      }
    });
  }

  UserRole? get currentRole => _currentRole;
  String get currentUserId => _currentUserId;
  String get currentUserName => _currentUserName;
  String get currentUserTitle => _currentUserTitle;

  void setSession({
    required UserRole role,
    required String userId,
    required String userName,
    required String userTitle,
  }) {
    _currentRole = role;
    _currentUserId = userId;
    _currentUserName = userName;
    _currentUserTitle = userTitle;
    activeCart.clear();
    notifyListeners();
  }

  void clearSession() {
    _currentRole = null;
    _currentUserId = '';
    _currentUserName = '';
    _currentUserTitle = '';
    activeCart.clear();
    notifyListeners();
  }

  // ---------- MENU ----------
  void addMenu({
    required String name,
    required String category,
    required int price,
  }) {
    final id = _menuSeq++;
    menus.add(
      MenuItem(
        id: id,
        name: name.trim(),
        category: category,
        price: price,
        imageUrl: 'https://placehold.co/100x100/d97706/ffffff?text=Menu',
      ),
    );
    _persist();
    notifyListeners();
  }

  void updateMenu({
    required int id,
    required String name,
    required String category,
    required int price,
  }) {
    final index = menus.indexWhere((m) => m.id == id);
    if (index == -1) return;
    menus[index]
      ..name = name.trim()
      ..category = category
      ..price = price;
    _persist();
    notifyListeners();
  }

  void deleteMenu(int id) {
    menus.removeWhere((m) => m.id == id);
    activeCart.removeWhere((c) => c.menu.id == id);
    _persist();
    notifyListeners();
  }

  // ---------- KARYAWAN ----------
  void addEmployee({
    required String name,
    required String role,
    required String shift,
  }) {
    final id = 'EMP-${(_empSeq++).toString().padLeft(2, '0')}';
    employees.add(
      Employee(id: id, name: name.trim(), role: role, shift: shift),
    );
    _persist();
    notifyListeners();
  }

  void removeEmployee(String id) {
    employees.removeWhere((e) => e.id == id);
    _persist();
    notifyListeners();
  }

  // ---------- MEJA ----------
  List<DiningTable> get activeTables => tables.where((t) => t.active).toList();

  List<String> get activeTableNames => activeTables.map((t) => t.name).toList();

  int get totalTableCapacity =>
      activeTables.fold(0, (sum, t) => sum + t.capacity);

  bool addTable({
    required String name,
    required String area,
    required int capacity,
  }) {
    final cleanName = name.trim();
    if (cleanName.isEmpty) return false;
    final exists = tables.any(
      (t) => t.name.toLowerCase() == cleanName.toLowerCase(),
    );
    if (exists) return false;

    final id = 'TBL-${(_tableSeq++).toString().padLeft(2, '0')}';
    tables.add(
      DiningTable(
        id: id,
        name: cleanName,
        area: area,
        capacity: capacity < 1 ? 1 : capacity,
      ),
    );
    _persist();
    notifyListeners();
    return true;
  }

  DiningTable addQuickTable({String area = 'Indoor', int capacity = 4}) {
    int num = 1;
    final existingNames = tables.map((t) => t.name.toLowerCase()).toSet();
    String candidate;
    do {
      final padded = num.toString().padLeft(2, '0');
      candidate = 'Meja $padded ($area)';
      num++;
    } while (existingNames.contains(candidate.toLowerCase()));

    final id = 'TBL-${(_tableSeq++).toString().padLeft(2, '0')}';
    final table = DiningTable(
      id: id,
      name: candidate,
      area: area,
      capacity: capacity < 1 ? 1 : capacity,
    );
    tables.add(table);
    _persist();
    notifyListeners();
    return table;
  }

  bool updateTable({
    required String id,
    required String name,
    required String area,
    required int capacity,
    required bool active,
  }) {
    final table = _firstOrNull(tables, (t) => t.id == id);
    if (table == null) return false;
    final cleanName = name.trim();
    if (cleanName.isEmpty) return false;
    final duplicate = tables.any(
      (t) => t.id != id && t.name.toLowerCase() == cleanName.toLowerCase(),
    );
    if (duplicate) return false;
    if (!active && table.active && activeTables.length <= 1) {
      return false;
    }

    table
      ..name = cleanName
      ..area = area
      ..capacity = capacity < 1 ? 1 : capacity
      ..active = active;
    _persist();
    notifyListeners();
    return true;
  }

  void adjustTableCapacity(String id, int delta) {
    final table = _firstOrNull(tables, (t) => t.id == id);
    if (table == null) return;
    final next = table.capacity + delta;
    table.capacity = next < 1 ? 1 : next;
    _persist();
    notifyListeners();
  }

  bool toggleTableActive(String id) {
    final table = _firstOrNull(tables, (t) => t.id == id);
    if (table == null) return false;
    if (table.active && activeTables.length <= 1) return false;
    table.active = !table.active;
    _persist();
    notifyListeners();
    return true;
  }

  bool removeTable(String id) {
    if (tables.length <= 1) return false;
    final target = _firstOrNull(tables, (t) => t.id == id);
    if (target == null) return false;
    if (target.active && activeTables.length <= 1) return false;
    tables.removeWhere((t) => t.id == id);
    _persist();
    notifyListeners();
    return true;
  }

  DiningTable? removeLastTable() {
    if (tables.length <= 1) return null;
    final candidate = _firstOrNull(
      tables.reversed,
      (t) => !(t.active && activeTables.length <= 1),
    );
    if (candidate == null) return null;
    tables.removeWhere((t) => t.id == candidate.id);
    _persist();
    notifyListeners();
    return candidate;
  }

  // ---------- KERANJANG & PESANAN ----------
  int get cartTotal => activeCart.fold(0, (sum, item) => sum + item.subtotal);

  void addToCart(MenuItem menu) {
    final index = activeCart.indexWhere((i) => i.menu.id == menu.id);
    if (index >= 0) {
      activeCart[index].qty++;
    } else {
      activeCart.add(CartItem(menu: menu));
    }
    notifyListeners();
  }

  void changeCartQty(int index, int delta) {
    if (index < 0 || index >= activeCart.length) return;
    activeCart[index].qty += delta;
    if (activeCart[index].qty <= 0) {
      activeCart.removeAt(index);
    }
    notifyListeners();
  }

  void removeCartItem(int index) {
    if (index < 0 || index >= activeCart.length) return;
    activeCart.removeAt(index);
    notifyListeners();
  }

  OrderItem? submitOrder({required String table, required String customer}) {
    if (activeCart.isEmpty) return null;
    final now = DateTime.now();
    final id = 'ORD-${(_orderSeq++).toString().padLeft(3, '0')}';
    final summary = activeCart
        .map((i) => '${i.qty}x ${i.menu.name}')
        .join(', ');
    final resolvedCustomer = customer.trim().isNotEmpty
        ? customer.trim()
        : (_currentRole == UserRole.pelanggan
              ? 'Pelanggan Online'
              : 'Pelanggan Umum');

    final order = OrderItem(
      id: id,
      date: formatDateKey(now),
      time: formatTimeWib(now),
      table: table,
      customer: resolvedCustomer,
      itemsSummary: summary,
      total: cartTotal,
    );

    orders.add(order);
    activeCart.clear();
    _persist();
    notifyListeners();
    return order;
  }

  void updateKitchenStatus(String orderId, String newStatus) {
    final order = _firstOrNull(orders, (o) => o.id == orderId);
    if (order == null) return;
    order.kitchenStatus = newStatus;
    _persist();
    notifyListeners();
  }

  void markOrderServed(String orderId) {
    final order = _firstOrNull(orders, (o) => o.id == orderId);
    if (order == null) return;
    order.kitchenStatus = order.isPaid ? 'Selesai' : 'Disajikan';
    _persist();
    notifyListeners();
  }

  OrderItem? payOrder(String orderId, String methodInfo) {
    final order = _firstOrNull(orders, (o) => o.id == orderId);
    if (order == null) return null;
    order.paymentStatus = 'Lunas';
    order.paymentMethod = methodInfo;
    order.paidAt = formatDateTimeId(DateTime.now());
    if (order.kitchenStatus == 'Disajikan') {
      order.kitchenStatus = 'Selesai';
    }
    _persist();
    notifyListeners();
    return order;
  }

  void cancelOrder(String orderId) {
    orders.removeWhere((o) => o.id == orderId);
    _persist();
    notifyListeners();
  }

  // ---------- RESERVASI ----------
  Reservation createReservation({
    required String name,
    required String phone,
    required String date,
    required String time,
    required int pax,
    required String table,
  }) {
    String code;
    do {
      code = 'COP-${1000 + _random.nextInt(9000)}';
    } while (reservations.any((r) => r.code == code));

    final res = Reservation(
      code: code,
      name: name.trim(),
      phone: phone.trim(),
      date: date,
      time: time,
      pax: pax,
      table: table,
    );
    reservations.add(res);
    _persist();
    notifyListeners();
    return res;
  }

  Reservation? findReservation(String code) {
    final normalized = code.trim().toUpperCase();
    return _firstOrNull(reservations, (r) => r.code == normalized);
  }

  Reservation? payReservation({
    required String code,
    required String type,
    required String method,
    required int amount,
  }) {
    final res = findReservation(code);
    if (res == null) return null;

    final now = DateTime.now();
    res.paidAmount = (res.paidAmount + amount).clamp(0, res.totalBill);
    res.paymentMethod = method;
    res.paidAt = formatDateTimeId(now);
    res.paidDate = formatDateKey(now);

    if (type == 'Lunas' ||
        type == 'Pelunasan' ||
        res.paidAmount >= res.totalBill) {
      res.status = 'Lunas';
    } else {
      res.status = 'DP 50% (Confirmed)';
    }
    _persist();
    notifyListeners();
    return res;
  }

  void checkInReservation(String code) {
    final res = findReservation(code);
    if (res == null) return;
    res.checkedIn = true;
    _persist();
    notifyListeners();
  }

  void cancelReservation(String code) {
    final res = findReservation(code);
    if (res == null) return;
    res.status = 'Cancelled';
    _persist();
    notifyListeners();
  }

  // ---------- INVENTARIS ----------
  void addIngredient({
    required String name,
    required int stock,
    required int minStock,
    required String unit,
    required String supplier,
    required String phone,
  }) {
    final code = 'ING-${(_ingSeq++).toString().padLeft(2, '0')}';
    ingredients.add(
      Ingredient(
        code: code,
        name: name.trim(),
        stock: stock,
        minStock: minStock,
        unit: unit.trim().isEmpty ? 'Pcs' : unit.trim(),
        supplier: supplier.trim().isEmpty ? 'Supplier Umum' : supplier.trim(),
        phone: phone.trim().isEmpty ? '6281234567890' : phone.trim(),
      ),
    );
    _persist();
    notifyListeners();
  }

  void updateIngredientStock({
    required String code,
    required int stock,
    required int minStock,
  }) {
    final ing = _firstOrNull(ingredients, (i) => i.code == code);
    if (ing == null) return;
    ing.stock = stock;
    ing.minStock = minStock;
    _persist();
    notifyListeners();
  }

  List<Ingredient> get lowStockIngredients =>
      ingredients.where((i) => i.isLow).toList();

  // ---------- PRESENSI ----------
  String _attendanceKey(String employeeId, DateTime dt) =>
      '${employeeId}_${formatDateKey(dt)}';

  /// Karyawan operasional yang memiliki menu Presensi Karyawan (Admin dikecualikan).
  List<Employee> get attendanceEmployees =>
      employees.where((e) => e.role.toLowerCase() != 'admin').toList();

  AttendanceRecord getTodayAttendance({
    required String employeeId,
    required String employeeName,
    required String role,
  }) {
    final now = DateTime.now();
    final key = _attendanceKey(employeeId, now);
    return _attendanceMap.putIfAbsent(
      key,
      () => AttendanceRecord(
        employeeId: employeeId,
        employeeName: employeeName,
        role: role,
        date: formatDateKey(now),
      ),
    );
  }

  AttendanceRecord? clockInCurrentUser() {
    final now = DateTime.now();
    final record = getTodayAttendance(
      employeeId: _currentUserId,
      employeeName: _currentUserName,
      role: _currentRole?.employeeRoleName ?? '-',
    );
    if (record.clockInTime != null || record.status != 'Belum Presensi') {
      return null;
    }
    record.status = 'Hadir (Bertugas)';
    record.clockIn = formatTimeWib(now);
    record.clockInTime = now;
    _persist();
    notifyListeners();
    return record;
  }

  AttendanceRecord? clockOutCurrentUser() {
    final now = DateTime.now();
    final record = getTodayAttendance(
      employeeId: _currentUserId,
      employeeName: _currentUserName,
      role: _currentRole?.employeeRoleName ?? '-',
    );
    if (record.clockInTime == null ||
        record.clockOutTime != null ||
        record.status == 'Selesai Shift') {
      return null;
    }
    record.status = 'Selesai Shift';
    record.clockOut = formatTimeWib(now);
    record.clockOutTime = now;
    _persist();
    notifyListeners();
    return record;
  }

  List<AttendanceRecord> getTodayAllAttendance() =>
      getAttendanceByDate(DateTime.now());

  List<AttendanceRecord> getAttendanceByDate(
    DateTime date, {
    String? employeeId,
  }) {
    final keyDate = formatDateKey(date);
    final baseList = attendanceEmployees;
    final list = employeeId == null
        ? baseList
        : baseList.where((e) => e.id == employeeId).toList();

    return list.map((e) {
      final key = '${e.id}_$keyDate';
      return _attendanceMap[key] ??
          AttendanceRecord(
            employeeId: e.id,
            employeeName: e.name,
            role: e.role,
            date: keyDate,
          );
    }).toList();
  }

  List<AttendanceRecord> getAttendanceRecordsInRange({
    required DateTime start,
    required DateTime end,
    String? employeeId,
  }) {
    final startDay = DateTime(start.year, start.month, start.day);
    final endDay = DateTime(end.year, end.month, end.day);
    final validEmpIds = attendanceEmployees.map((e) => e.id).toSet();

    final result = <AttendanceRecord>[];
    for (final rec in _attendanceMap.values) {
      if (rec.status == 'Belum Presensi') continue;
      if (!validEmpIds.contains(rec.employeeId)) continue;
      if (employeeId != null && rec.employeeId != employeeId) continue;
      final dt = DateTime.tryParse(rec.date);
      if (dt == null) continue;
      final recDay = DateTime(dt.year, dt.month, dt.day);
      if (!recDay.isBefore(startDay) && !recDay.isAfter(endDay)) {
        result.add(rec);
      }
    }

    result.sort((a, b) {
      final dateCmp = b.date.compareTo(a.date);
      if (dateCmp != 0) return dateCmp;
      return a.employeeName.compareTo(b.employeeName);
    });
    return result;
  }

  List<AttendanceSummary> getAttendanceSummaries({
    required DateTime start,
    required DateTime end,
    String? employeeId,
  }) {
    final startDay = DateTime.utc(start.year, start.month, start.day);
    final endDay = DateTime.utc(end.year, end.month, end.day);
    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final todayKey = formatDateKey(now);

    final activeEnd = endDay.isAfter(today) ? today : endDay;
    final elapsedDays = activeEnd.isBefore(startDay)
        ? 0
        : activeEnd.difference(startDay).inDays + 1;

    final includesToday =
        !today.isBefore(startDay) && !today.isAfter(activeEnd);

    final baseEmployees = attendanceEmployees;
    final filteredEmployees = employeeId == null
        ? baseEmployees
        : baseEmployees.where((e) => e.id == employeeId).toList();

    final rangeRecords = elapsedDays == 0
        ? <AttendanceRecord>[]
        : getAttendanceRecordsInRange(
            start: start,
            end: activeEnd,
            employeeId: employeeId,
          );

    return filteredEmployees.map((emp) {
      final empRecords = rangeRecords
          .where((r) => r.employeeId == emp.id)
          .toList();

      int completed = 0;
      int activeToday = 0;
      int missedClockOut = 0;
      int totalMins = 0;
      bool presentToday = false;

      for (final r in empRecords) {
        if (r.status == 'Selesai Shift') {
          completed++;
          totalMins += r.durationMinutes;
          if (r.date == todayKey) presentToday = true;
        } else if (r.status == 'Hadir (Bertugas)') {
          if (r.date == todayKey) {
            activeToday++;
            presentToday = true;
          } else {
            missedClockOut++;
          }
          totalMins += r.durationMinutes;
        }
      }

      final present = completed + activeToday + missedClockOut;
      final absent = (elapsedDays - present).clamp(0, elapsedDays);
      final notClockedInToday = (includesToday && !presentToday) ? 1 : 0;
      final pastAbsent = (absent - notClockedInToday).clamp(0, absent);

      return AttendanceSummary(
        employeeId: emp.id,
        employeeName: emp.name,
        role: emp.role,
        totalDaysInPeriod: elapsedDays,
        presentDays: present,
        completedShifts: completed,
        activeTodayShifts: activeToday,
        missedClockOutShifts: missedClockOut,
        absentDays: absent,
        pastAbsentDays: pastAbsent,
        notClockedInToday: notClockedInToday,
        totalMinutes: totalMins,
        records: empRecords,
      );
    }).toList();
  }

  int seedSampleAttendance() {
    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final startOfYear = DateTime(now.year, 1, 1);
    final effectiveStart = startOfYear.isAfter(yesterday)
        ? DateTime(now.year, now.month, now.day - 30)
        : startOfYear;

    int added = 0;
    for (
      DateTime d = effectiveStart;
      !d.isAfter(yesterday);
      d = DateTime(d.year, d.month, d.day + 1)
    ) {
      for (final emp in attendanceEmployees) {
        final key = _attendanceKey(emp.id, d);
        if (_attendanceMap.containsKey(key)) continue;

        final roll = _random.nextInt(100);
        if (roll < 12) continue;

        final isAfternoon = emp.shift.toLowerCase().contains('siang');
        final inHour = isAfternoon ? 14 : 8;
        final inMin = _random.nextInt(20);
        final clockInDt = DateTime(d.year, d.month, d.day, inHour, inMin);

        if (roll < 16) {
          _attendanceMap[key] = AttendanceRecord(
            employeeId: emp.id,
            employeeName: emp.name,
            role: emp.role,
            date: formatDateKey(d),
            status: 'Hadir (Bertugas)',
            clockIn: formatTimeWib(clockInDt),
            clockInTime: clockInDt,
          );
        } else {
          final workMinutes = 450 + _random.nextInt(60);
          final clockOutDt = clockInDt.add(Duration(minutes: workMinutes));
          _attendanceMap[key] = AttendanceRecord(
            employeeId: emp.id,
            employeeName: emp.name,
            role: emp.role,
            date: formatDateKey(d),
            status: 'Selesai Shift',
            clockIn: formatTimeWib(clockInDt),
            clockOut: formatTimeWib(clockOutDt),
            clockInTime: clockInDt,
            clockOutTime: clockOutDt,
          );
        }
        added++;
      }
    }

    if (added > 0) {
      _persist();
      notifyListeners();
    }
    return added;
  }

  // ---------- RINGKASAN KEUANGAN & GRAFIK ----------
  int get orderRevenue =>
      orders.where((o) => o.isPaid).fold(0, (sum, o) => sum + o.total);

  int get bookingRevenue =>
      reservations.fold(0, (sum, r) => sum + r.paidAmount);

  int get totalRevenue => orderRevenue + bookingRevenue;

  int get paidOrdersCount => orders.where((o) => o.isPaid).length;

  int get runningOrdersCount => orders.where((o) => !o.isCompleted).length;

  List<OrderItem> get unpaidOrders => orders.where((o) => !o.isPaid).toList();

  List<Reservation> get activeReservations => reservations
      .where((r) => !r.isPaidInFull && r.status != 'Cancelled')
      .toList();

  List<int> weeklySalesData() {
    final totals = List<int>.filled(7, 0);
    final now = DateTime.now();
    final startOfWeek = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 7));

    for (final o in orders) {
      if (!o.isPaid) continue;
      final dt = DateTime.tryParse(o.date);
      if (dt != null && !dt.isBefore(startOfWeek) && dt.isBefore(endOfWeek)) {
        totals[dt.weekday - 1] += o.total;
      }
    }
    for (final r in reservations) {
      if (r.paidAmount <= 0 || r.paidDate == null) continue;
      final dt = DateTime.tryParse(r.paidDate!);
      if (dt != null && !dt.isBefore(startOfWeek) && dt.isBefore(endOfWeek)) {
        totals[dt.weekday - 1] += r.paidAmount;
      }
    }
    return totals;
  }
}
