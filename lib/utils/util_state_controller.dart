import 'package:flutter/material.dart';

class UtilItem {
  final String label;
  final IconData icon;
  final Color color;
  bool pinned;

  UtilItem({
    required this.label,
    required this.icon,
    required this.color,
    this.pinned = false,
  });
}

/// Shared state cho danh sách tiện ích — dùng chung giữa HomeTab và UtilTab.
class UtilStateController with ChangeNotifier {
  final List<UtilItem> items = [
    UtilItem(label: 'Âm lịch',     icon: Icons.calendar_month,           color: const Color(0xFFE53935), pinned: true),
    UtilItem(label: 'Thời tiết',   icon: Icons.cloud,                    color: const Color(0xFF1E88E5), pinned: true),
    UtilItem(label: 'Giá vàng',    icon: Icons.monetization_on,          color: const Color(0xFFFFB300), pinned: true),
    UtilItem(label: 'Giá xăng',    icon: Icons.local_gas_station,        color: const Color(0xFF43A047), pinned: true),
    UtilItem(label: 'Bóng đá',     icon: Icons.sports_soccer,            color: const Color(0xFF43A047), pinned: false),
    UtilItem(label: 'Lãi suất',    icon: Icons.savings,                  color: const Color(0xFFFF7043), pinned: false),
    UtilItem(label: 'Xổ số',       icon: Icons.confirmation_num_outlined, color: const Color(0xFF9E9E9E), pinned: false),
    UtilItem(label: 'Chứng khoán', icon: Icons.bar_chart,                color: const Color(0xFF1565C0), pinned: false),
    UtilItem(label: 'Ngoại tệ',    icon: Icons.currency_exchange,        color: const Color(0xFFFF7043), pinned: false),
    UtilItem(label: 'Giao thông',  icon: Icons.directions_car,           color: const Color(0xFF757575), pinned: false),
    UtilItem(label: 'Nhân ái',     icon: Icons.volunteer_activism,       color: const Color(0xFF00A862), pinned: false),
  ];

  List<UtilItem> get pinned => items.where((e) => e.pinned).toList();

  void togglePin(UtilItem item) {
    item.pinned = !item.pinned;
    notifyListeners();
  }
}