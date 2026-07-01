import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../config/theme.dart';
import '../../../providers/staff_provider.dart';

class StaffScanQrScreen extends StatefulWidget {
  const StaffScanQrScreen({super.key});

  @override
  State<StaffScanQrScreen> createState() => _StaffScanQrScreenState();
}

class _StaffScanQrScreenState extends State<StaffScanQrScreen> {
  final _controller = TextEditingController();
  bool _scanning = false;
  Map<String, dynamic>? _result;
  String? _error;

  Future<void> _handleScan() async {
    final code = _controller.text.trim();
    if (code.isEmpty) return;

    setState(() {
      _scanning = true;
      _error = null;
      _result = null;
    });

    final staff = context.read<StaffProvider>();
    final res = await staff.scanQr(code);

    if (mounted) {
      setState(() {
        _scanning = false;
        if (res != null) {
          _result = res;
          _controller.clear();
        } else {
          _error = staff.error ?? 'Mã QR không hợp lệ';
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Quét QR'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Icon
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.qr_code_scanner,
                  size: 56, color: AppColors.primary),
            ),
            const SizedBox(height: 20),
            const Text(
              'Nhập mã QR đơn hàng',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary),
            ),
            const SizedBox(height: 6),
            const Text(
              'Nhập mã QR trên vé nhận hàng của khách để xác nhận hoàn tất đơn',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.textLight),
            ),
            const SizedBox(height: 24),
            // Input
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: 'Nhập mã QR...',
                prefixIcon: const Icon(Icons.qr_code),
                suffixIcon: _scanning
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2)),
                      )
                    : IconButton(
                        icon:
                            const Icon(Icons.send, color: AppColors.secondary),
                        onPressed: _handleScan),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: AppColors.white,
              ),
              onSubmitted: (_) => _handleScan(),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _scanning ? null : _handleScan,
                icon: const Icon(Icons.check_circle, size: 20),
                label: Text(_scanning ? 'Đang xử lý...' : 'Xác nhận QR'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                  foregroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Result / Error
            if (_error != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: AppColors.accent.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: AppColors.accent),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Text(_error!,
                            style: const TextStyle(
                                color: AppColors.accent,
                                fontWeight: FontWeight.w600))),
                  ],
                ),
              ),
            if (_result != null) _buildResultCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    final status = _result!['status'] ?? '';
    final amount = _result!['totalAmount'] ?? 0;
    final user = _result!['user'] as Map<String, dynamic>?;
    final profile = user?['profile'] as Map<String, dynamic>?;
    final name = profile?['fullName'] ?? user?['email'] ?? '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.check_circle, color: AppColors.success, size: 24),
              SizedBox(width: 8),
              Text('Xác nhận thành công!',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.success)),
            ],
          ),
          const SizedBox(height: 12),
          _infoRow('Khách hàng', name),
          _infoRow('Trạng thái', status),
          _infoRow('Tổng tiền', '$amountđ'),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          SizedBox(
              width: 100,
              child: Text(label,
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textLight))),
          Expanded(
              child: Text(value,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}
