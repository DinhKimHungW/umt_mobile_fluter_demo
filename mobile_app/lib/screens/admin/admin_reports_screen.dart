import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/constants.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';
import '../../widgets/common_widgets.dart';
import 'admin_utils.dart';

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  bool _loading = true;
  String _type = 'all';
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();
  JsonMap _summary = {};
  List<dynamic> _byDate = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res =
          await ApiService.get(ApiConstants.adminRevenueReport, queryParams: {
        'type': _type,
        'startDate': apiDate(_startDate),
        'endDate': apiDate(_endDate),
      });
      final data = asMap(res['data']);
      if (!mounted) return;
      setState(() {
        _summary = asMap(data['summary']);
        _byDate = asList(data['byDate']);
      });
    } catch (e) {
      if (mounted) showAdminSnack(context, e.toString(), success: false);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pickDate(bool start) async {
    final current = start ? _startDate : _endDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null) return;
    setState(() {
      if (start) {
        _startDate = picked;
        if (_startDate.isAfter(_endDate)) _endDate = _startDate;
      } else {
        _endDate = picked;
        if (_endDate.isBefore(_startDate)) _startDate = _endDate;
      }
    });
    _load();
  }

  Future<void> _copyCsv() async {
    if (_byDate.isEmpty) {
      showAdminSnack(context, 'Không có dữ liệu để xuất', success: false);
      return;
    }
    final rows = <List<String>>[
      ['Ngày', 'Shop (VND)', 'Căn tin (VND)', 'Tổng (VND)'],
      ..._byDate.map((row) {
        final data = asMap(row);
        return [
          data['date']?.toString() ?? '',
          doubleValue(data['shop']).toStringAsFixed(0),
          doubleValue(data['canteen']).toStringAsFixed(0),
          doubleValue(data['total']).toStringAsFixed(0),
        ];
      }),
      [],
      [
        'Tổng kết',
        doubleValue(_summary['shopRevenue']).toStringAsFixed(0),
        doubleValue(_summary['canteenRevenue']).toStringAsFixed(0),
        doubleValue(_summary['totalRevenue']).toStringAsFixed(0),
      ],
      ['Số đơn Shop', intValue(_summary['shopOrderCount']).toString(), '', ''],
      [
        'Số đơn Căn tin',
        intValue(_summary['canteenOrderCount']).toString(),
        '',
        ''
      ],
    ];
    final csv = rows.map((row) => row.map(_csvCell).join(',')).join('\n');
    await Clipboard.setData(ClipboardData(text: csv));
    if (mounted) showAdminSnack(context, 'Đã sao chép CSV báo cáo');
  }

  String _csvCell(String value) {
    final escaped = value.replaceAll('"', '""');
    return '"$escaped"';
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                  value: 'all',
                  label: Text('Tất cả'),
                  icon: Icon(Icons.all_inclusive)),
              ButtonSegment(
                  value: 'shop',
                  label: Text('Shop'),
                  icon: Icon(Icons.shopping_bag_outlined)),
              ButtonSegment(
                  value: 'canteen',
                  label: Text('Căn tin'),
                  icon: Icon(Icons.restaurant_outlined)),
            ],
            selected: {_type},
            onSelectionChanged: (s) {
              setState(() => _type = s.first);
              _load();
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickDate(true),
                  icon: const Icon(Icons.event),
                  label: Text('Từ ${displayDate(_startDate)}'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickDate(false),
                  icon: const Icon(Icons.event_available),
                  label: Text('Đến ${displayDate(_endDate)}'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _byDate.isEmpty ? null : _copyCsv,
              icon: const Icon(Icons.download_outlined),
              label: const Text('Xuất CSV'),
            ),
          ),
          const SizedBox(height: 16),
          if (_loading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: CircularProgressIndicator(),
              ),
            )
          else ...[
            AdminStatCard(
              icon: Icons.payments_outlined,
              label: 'Tổng doanh thu',
              value: money(_summary['totalRevenue']),
              color: AppColors.accent,
            ),
            const SizedBox(height: 10),
            AdminStatCard(
              icon: Icons.shopping_bag_outlined,
              label: 'Doanh thu Shop',
              value:
                  '${money(_summary['shopRevenue'])} • ${intValue(_summary['shopOrderCount'])} đơn',
              color: AppColors.secondary,
            ),
            const SizedBox(height: 10),
            AdminStatCard(
              icon: Icons.restaurant_outlined,
              label: 'Doanh thu căn tin',
              value:
                  '${money(_summary['canteenRevenue'])} • ${intValue(_summary['canteenOrderCount'])} đơn',
              color: AppColors.success,
            ),
            const AdminSectionHeader(title: 'Chi tiết theo ngày'),
            if (_byDate.isEmpty)
              const AdminEmptyState(
                  message: 'Không có dữ liệu trong khoảng thời gian này')
            else
              ..._byDate.map((row) {
                final data = asMap(row);
                return BorderedCard(
                  margin: const EdgeInsets.only(bottom: 10),
                  borderWidth: 1.5,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          BoldItalicText(displayDate(data['date']),
                              fontSize: 15),
                          BoldItalicText(money(data['total']),
                              fontSize: 15, color: AppColors.accent),
                        ],
                      ),
                      const Divider(),
                      Row(
                        children: [
                          Expanded(child: Text('Shop\n${money(data['shop'])}')),
                          Expanded(
                              child:
                                  Text('Căn tin\n${money(data['canteen'])}')),
                        ],
                      ),
                    ],
                  ),
                );
              }),
          ],
        ],
      ),
    );
  }
}
