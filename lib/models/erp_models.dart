enum UserRole { admin, kasir, pelayan, dapur, pelanggan }

extension UserRoleExt on UserRole {
  String get key => name;

  String get title {
    switch (this) {
      case UserRole.admin:
        return 'Pemilik / Admin';
      case UserRole.kasir:
        return 'Kasir & Pembayaran';
      case UserRole.pelayan:
        return 'Pelayan / Waiter';
      case UserRole.dapur:
        return 'Dapur & Inventaris';
      case UserRole.pelanggan:
        return 'Pelanggan Publik';
    }
  }

  String get dropdownLabel {
    switch (this) {
      case UserRole.admin:
        return 'Pemilik / Admin (Akses Penuh ERP & Laporan)';
      case UserRole.kasir:
        return 'Kasir (Pembayaran & Konfirmasi Booking)';
      case UserRole.pelayan:
        return 'Pelayan / Waiter (Pemesanan & Status Meja)';
      case UserRole.dapur:
        return 'Dapur (Pesanan, Stok & Supplier)';
      case UserRole.pelanggan:
        return 'Pelanggan (Website Publik & Booking Online)';
    }
  }

  String get employeeRoleName {
    switch (this) {
      case UserRole.admin:
        return 'Admin';
      case UserRole.kasir:
        return 'Kasir';
      case UserRole.pelayan:
        return 'Pelayan';
      case UserRole.dapur:
        return 'Dapur';
      case UserRole.pelanggan:
        return 'Pelanggan';
    }
  }
}

class MenuItem {
  final int id;
  String name;
  String category;
  int price;
  bool available;
  String imageUrl;

  MenuItem({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    this.available = true,
    required this.imageUrl,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category,
    'price': price,
    'available': available,
    'imageUrl': imageUrl,
  };

  factory MenuItem.fromJson(Map<String, dynamic> json) => MenuItem(
    id: (json['id'] as num?)?.toInt() ?? 0,
    name: json['name'] as String? ?? '',
    category: json['category'] as String? ?? 'Minuman',
    price: (json['price'] as num?)?.toInt() ?? 0,
    available: json['available'] as bool? ?? true,
    imageUrl:
        json['imageUrl'] as String? ??
        'https://placehold.co/100x100/d97706/ffffff?text=Menu',
  );
}

class CartItem {
  final MenuItem menu;
  int qty;

  CartItem({required this.menu, this.qty = 1});

  int get subtotal => menu.price * qty;
}

class OrderItem {
  final String id;
  final String date; // YYYY-MM-DD
  final String time; // HH:mm WIB
  final String table;
  final String customer;
  final String itemsSummary;
  final int total;
  String kitchenStatus; // Menunggu | Diproses | Siap Saji | Disajikan | Selesai
  String paymentStatus; // Belum Bayar | Lunas
  String paymentMethod;
  String paidAt;

  OrderItem({
    required this.id,
    required this.date,
    required this.time,
    required this.table,
    required this.customer,
    required this.itemsSummary,
    required this.total,
    this.kitchenStatus = 'Menunggu',
    this.paymentStatus = 'Belum Bayar',
    this.paymentMethod = '-',
    this.paidAt = '-',
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date,
    'time': time,
    'table': table,
    'customer': customer,
    'itemsSummary': itemsSummary,
    'total': total,
    'kitchenStatus': kitchenStatus,
    'paymentStatus': paymentStatus,
    'paymentMethod': paymentMethod,
    'paidAt': paidAt,
  };

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
    id: json['id'] as String? ?? 'ORD-000',
    date: json['date'] as String? ?? '',
    time: json['time'] as String? ?? '',
    table: json['table'] as String? ?? '',
    customer: json['customer'] as String? ?? 'Pelanggan Umum',
    itemsSummary: json['itemsSummary'] as String? ?? '',
    total: (json['total'] as num?)?.toInt() ?? 0,
    kitchenStatus: json['kitchenStatus'] as String? ?? 'Menunggu',
    paymentStatus: json['paymentStatus'] as String? ?? 'Belum Bayar',
    paymentMethod: json['paymentMethod'] as String? ?? '-',
    paidAt: json['paidAt'] as String? ?? '-',
  );

  bool get isPaid => paymentStatus == 'Lunas';

  bool get isCompleted =>
      kitchenStatus == 'Selesai' || (kitchenStatus == 'Disajikan' && isPaid);
}

class Employee {
  final String id;
  String name;
  String role; // Admin | Kasir | Pelayan | Dapur
  String shift;
  String status;

  Employee({
    required this.id,
    required this.name,
    required this.role,
    required this.shift,
    this.status = 'Aktif',
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'role': role,
    'shift': shift,
    'status': status,
  };

  factory Employee.fromJson(Map<String, dynamic> json) => Employee(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? '',
    role: json['role'] as String? ?? 'Kasir',
    shift: json['shift'] as String? ?? 'Shift Pagi (08:00 - 16:00)',
    status: json['status'] as String? ?? 'Aktif',
  );
}

class Reservation {
  final String code;
  final String name;
  final String phone;
  final String date;
  final String time;
  final int pax;
  final String table;
  final int totalBill;
  String status; // Pending | DP 50% (Confirmed) | Lunas | Cancelled
  int paidAmount;
  String paymentMethod;
  String paidAt;
  String? paidDate; // YYYY-MM-DD
  bool checkedIn;

  Reservation({
    required this.code,
    required this.name,
    required this.phone,
    required this.date,
    required this.time,
    required this.pax,
    required this.table,
    this.totalBill = 100000,
    this.status = 'Pending',
    this.paidAmount = 0,
    this.paymentMethod = '-',
    this.paidAt = '-',
    this.paidDate,
    this.checkedIn = false,
  });

  Map<String, dynamic> toJson() => {
    'code': code,
    'name': name,
    'phone': phone,
    'date': date,
    'time': time,
    'pax': pax,
    'table': table,
    'totalBill': totalBill,
    'status': status,
    'paidAmount': paidAmount,
    'paymentMethod': paymentMethod,
    'paidAt': paidAt,
    'paidDate': paidDate,
    'checkedIn': checkedIn,
  };

  factory Reservation.fromJson(Map<String, dynamic> json) => Reservation(
    code: json['code'] as String? ?? '',
    name: json['name'] as String? ?? '',
    phone: json['phone'] as String? ?? '',
    date: json['date'] as String? ?? '',
    time: json['time'] as String? ?? '',
    pax: (json['pax'] as num?)?.toInt() ?? 2,
    table: json['table'] as String? ?? 'Area Indoor AC',
    totalBill: (json['totalBill'] as num?)?.toInt() ?? 100000,
    status: json['status'] as String? ?? 'Pending',
    paidAmount: (json['paidAmount'] as num?)?.toInt() ?? 0,
    paymentMethod: json['paymentMethod'] as String? ?? '-',
    paidAt: json['paidAt'] as String? ?? '-',
    paidDate: json['paidDate'] as String?,
    checkedIn: json['checkedIn'] as bool? ?? false,
  );

  int get remainingAmount => (totalBill - paidAmount).clamp(0, totalBill);
  bool get isPaidInFull => paidAmount >= totalBill || status == 'Lunas';
}

class Ingredient {
  final String code;
  String name;
  int stock;
  int minStock;
  String unit;
  String supplier;
  String phone;

  Ingredient({
    required this.code,
    required this.name,
    required this.stock,
    required this.minStock,
    required this.unit,
    required this.supplier,
    required this.phone,
  });

  Map<String, dynamic> toJson() => {
    'code': code,
    'name': name,
    'stock': stock,
    'minStock': minStock,
    'unit': unit,
    'supplier': supplier,
    'phone': phone,
  };

  factory Ingredient.fromJson(Map<String, dynamic> json) => Ingredient(
    code: json['code'] as String? ?? '',
    name: json['name'] as String? ?? '',
    stock: (json['stock'] as num?)?.toInt() ?? 0,
    minStock: (json['minStock'] as num?)?.toInt() ?? 0,
    unit: json['unit'] as String? ?? 'Pcs',
    supplier: json['supplier'] as String? ?? 'Supplier Umum',
    phone: json['phone'] as String? ?? '',
  );

  bool get isLow => stock < minStock;
}

class AttendanceRecord {
  final String employeeId;
  final String employeeName;
  final String role;
  final String date; // YYYY-MM-DD
  String status; // Belum Presensi | Hadir (Bertugas) | Selesai Shift
  String clockIn;
  String clockOut;
  DateTime? clockInTime;
  DateTime? clockOutTime;

  AttendanceRecord({
    required this.employeeId,
    required this.employeeName,
    required this.role,
    required this.date,
    this.status = 'Belum Presensi',
    this.clockIn = '-',
    this.clockOut = '-',
    this.clockInTime,
    this.clockOutTime,
  });

  Map<String, dynamic> toJson() => {
    'employeeId': employeeId,
    'employeeName': employeeName,
    'role': role,
    'date': date,
    'status': status,
    'clockIn': clockIn,
    'clockOut': clockOut,
    'clockInTime': clockInTime?.toIso8601String(),
    'clockOutTime': clockOutTime?.toIso8601String(),
  };

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) =>
      AttendanceRecord(
        employeeId: json['employeeId'] as String? ?? '',
        employeeName: json['employeeName'] as String? ?? '',
        role: json['role'] as String? ?? '',
        date: json['date'] as String? ?? '',
        status: json['status'] as String? ?? 'Belum Presensi',
        clockIn: json['clockIn'] as String? ?? '-',
        clockOut: json['clockOut'] as String? ?? '-',
        clockInTime: json['clockInTime'] != null
            ? DateTime.tryParse(json['clockInTime'] as String)
            : null,
        clockOutTime: json['clockOutTime'] != null
            ? DateTime.tryParse(json['clockOutTime'] as String)
            : null,
      );

  int get durationMinutes {
    if (clockInTime == null) return 0;
    if (clockOutTime != null) {
      final diff = clockOutTime!.difference(clockInTime!).inMinutes;
      return diff > 0 ? diff : 0;
    }
    final now = DateTime.now();
    final isSameDay =
        clockInTime!.year == now.year &&
        clockInTime!.month == now.month &&
        clockInTime!.day == now.day;
    if (isSameDay) {
      final diff = now.difference(clockInTime!).inMinutes;
      return diff > 0 ? diff : 0;
    }
    return 0;
  }

  String get durationText {
    if (clockInTime == null) return '-';
    if (clockOutTime == null) {
      final now = DateTime.now();
      final isSameDay =
          clockInTime!.year == now.year &&
          clockInTime!.month == now.month &&
          clockInTime!.day == now.day;
      if (!isSameDay) return 'Lupa Pulang';
    }
    final totalMins = durationMinutes;
    final hours = totalMins ~/ 60;
    final mins = totalMins.remainder(60);
    return '${hours}j ${mins}m';
  }
}

enum AttendancePeriod { harian, mingguan, bulanan, tahunan }

class AttendanceSummary {
  final String employeeId;
  final String employeeName;
  final String role;
  final int totalDaysInPeriod; // Hari efektif s/d hari ini
  final int presentDays;
  final int completedShifts;
  final int activeTodayShifts; // Sedang bertugas hari ini
  final int missedClockOutShifts; // Hari lampau hadir, lupa presensi pulang
  final int absentDays; // pastAbsentDays + notClockedInToday
  final int pastAbsentDays; // Tidak hadir pada tanggal yang sudah lewat
  final int notClockedInToday; // 1 jika hari ini masuk periode & belum absen
  final int totalMinutes;
  final List<AttendanceRecord> records;

  const AttendanceSummary({
    required this.employeeId,
    required this.employeeName,
    required this.role,
    required this.totalDaysInPeriod,
    required this.presentDays,
    required this.completedShifts,
    this.activeTodayShifts = 0,
    this.missedClockOutShifts = 0,
    required this.absentDays,
    this.pastAbsentDays = 0,
    this.notClockedInToday = 0,
    required this.totalMinutes,
    required this.records,
  });

  int get incompleteShifts => activeTodayShifts + missedClockOutShifts;

  double get attendanceRate {
    if (totalDaysInPeriod <= 0) return 0;
    return (presentDays / totalDaysInPeriod) * 100;
  }

  String get totalDurationText {
    if (totalMinutes <= 0) return '0j 0m';
    final hours = totalMinutes ~/ 60;
    final mins = totalMinutes.remainder(60);
    return '${hours}j ${mins}m';
  }
}

class DiningTable {
  final String id;
  String name;
  String area;
  int capacity;
  bool active;

  DiningTable({
    required this.id,
    required this.name,
    required this.area,
    this.capacity = 4,
    this.active = true,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'area': area,
    'capacity': capacity,
    'active': active,
  };

  factory DiningTable.fromJson(Map<String, dynamic> json) => DiningTable(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? '',
    area: json['area'] as String? ?? 'Indoor',
    capacity: (json['capacity'] as num?)?.toInt() ?? 4,
    active: json['active'] as bool? ?? true,
  );
}
