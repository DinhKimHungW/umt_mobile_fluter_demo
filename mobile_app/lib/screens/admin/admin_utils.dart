import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../config/theme.dart';
import '../../widgets/common_widgets.dart';

typedef JsonMap = Map<String, dynamic>;

final _moneyFmt = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');
final _dateFmt = DateFormat('dd/MM/yyyy');
final _timeFmt = DateFormat('dd/MM HH:mm');
final _apiDateFmt = DateFormat('yyyy-MM-dd');

String money(dynamic value) {
  final n = value is num ? value : num.tryParse(value?.toString() ?? '') ?? 0;
  return _moneyFmt.format(n);
}

String apiDate(DateTime value) => _apiDateFmt.format(value);

String displayDate(dynamic value) {
  final date =
      value is DateTime ? value : DateTime.tryParse(value?.toString() ?? '');
  return date == null ? '-' : _dateFmt.format(date.toLocal());
}

String displayTime(dynamic value) {
  final date =
      value is DateTime ? value : DateTime.tryParse(value?.toString() ?? '');
  return date == null ? '-' : _timeFmt.format(date.toLocal());
}

DateTime weekMonday(DateTime value) {
  final d = DateTime(value.year, value.month, value.day);
  return d.subtract(Duration(days: d.weekday - 1));
}

String shortId(dynamic value) {
  final text = value?.toString() ?? '';
  if (text.length <= 8) return text;
  return '${text.substring(0, 8)}...';
}

String userName(dynamic user) {
  if (user is! Map) return 'Khách hàng';
  final profile = user['profile'];
  if (profile is Map && (profile['fullName']?.toString().isNotEmpty ?? false)) {
    return profile['fullName'].toString();
  }
  if (user['fullName']?.toString().isNotEmpty ?? false) {
    return user['fullName'].toString();
  }
  return user['email']?.toString() ?? 'Khách hàng';
}

String userEmail(dynamic user) {
  if (user is! Map) return '';
  return user['email']?.toString() ?? '';
}

String roleLabel(String role) {
  switch (role) {
    case 'ADMIN':
      return 'Admin';
    case 'CANTEEN_STAFF':
      return 'Nhân viên';
    default:
      return 'Khách';
  }
}

String statusLabel(String status) {
  switch (status) {
    case 'PLACED':
      return 'Đã đặt';
    case 'PREPARING':
      return 'Đang chuẩn bị';
    case 'READY':
      return 'Sẵn sàng';
    case 'COMPLETED':
      return 'Hoàn thành';
    case 'CANCELLED':
      return 'Đã huỷ';
    default:
      return status;
  }
}

Color statusColor(String status) {
  switch (status) {
    case 'PLACED':
      return AppColors.secondary;
    case 'PREPARING':
      return Colors.orange;
    case 'READY':
      return AppColors.success;
    case 'COMPLETED':
      return AppColors.primary;
    case 'CANCELLED':
      return AppColors.accent;
    default:
      return AppColors.textLight;
  }
}

String? nextStatus(String status) {
  switch (status) {
    case 'PLACED':
      return 'PREPARING';
    case 'PREPARING':
      return 'READY';
    case 'READY':
      return 'COMPLETED';
    default:
      return null;
  }
}

int intValue(dynamic value, [int fallback = 0]) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

double doubleValue(dynamic value, [double fallback = 0]) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? fallback;
}

List<dynamic> asList(dynamic value) => value is List ? value : const [];

JsonMap asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return <String, dynamic>{};
}

void showAdminSnack(BuildContext context, String message,
    {bool success = true}) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: success ? AppColors.success : AppColors.accent,
    ),
  );
}

Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String message,
  String confirmText = 'Xác nhận',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Huỷ')),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmText,
              style: const TextStyle(color: AppColors.accent)),
        ),
      ],
    ),
  );
  return result == true;
}

class AdminSearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String>? onChanged;

  const AdminSearchField({
    super.key,
    required this.controller,
    required this.hintText,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: hintText,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    controller.clear();
                    onChanged?.call('');
                  },
                ),
        ),
      ),
    );
  }
}

class AdminEmptyState extends StatelessWidget {
  final IconData icon;
  final String message;

  const AdminEmptyState({
    super.key,
    this.icon = Icons.inbox_outlined,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: AppColors.textLight),
            const SizedBox(height: 12),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textLight)),
          ],
        ),
      ),
    );
  }
}

class AdminStatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const AdminStatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: color, width: 5)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        color: AppColors.textLight, fontSize: 12)),
                const SizedBox(height: 3),
                BoldItalicText(value, color: color, fontSize: 17, maxLines: 1),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AdminSectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;

  const AdminSectionHeader({super.key, required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BoldItalicText(title, fontSize: 18),
          if (subtitle != null) ...[
            const SizedBox(height: 3),
            Text(subtitle!,
                style:
                    const TextStyle(color: AppColors.textLight, fontSize: 12)),
          ],
        ],
      ),
    );
  }
}
