import 'package:flutter/material.dart';
import '../../config/constants.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';
import '../../widgets/common_widgets.dart';
import 'admin_utils.dart';

class AdminReviewsScreen extends StatefulWidget {
  const AdminReviewsScreen({super.key});

  @override
  State<AdminReviewsScreen> createState() => _AdminReviewsScreenState();
}

class _AdminReviewsScreenState extends State<AdminReviewsScreen> {
  bool _loading = true;
  List<dynamic> _reviews = [];
  int _page = 1;
  int _totalPages = 1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({int? page}) async {
    if (page != null) _page = page;
    setState(() => _loading = true);
    try {
      final res = await ApiService.get(
        ApiConstants.adminReviews,
        queryParams: {'page': '$_page', 'limit': '20'},
      );
      final data = asMap(res['data']);
      if (!mounted) return;
      setState(() {
        _reviews = asList(data['reviews']);
        _totalPages = intValue(asMap(data['pagination'])['totalPages'], 1);
      });
    } catch (e) {
      if (mounted) showAdminSnack(context, e.toString(), success: false);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _delete(JsonMap review) async {
    final ok = await confirmAction(
      context,
      title: 'Xoá đánh giá?',
      message:
          'Xoá đánh giá cho sản phẩm "${asMap(review['product'])['name'] ?? ''}"?',
      confirmText: 'Xoá',
    );
    if (!ok) return;
    try {
      await ApiService.delete(
          ApiConstants.adminReview(review['id'].toString()));
      if (mounted) showAdminSnack(context, 'Đã xoá đánh giá');
      await _load();
    } catch (e) {
      if (mounted) showAdminSnack(context, e.toString(), success: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          child: Row(
            children: [
              const BoldItalicText('Đánh giá sản phẩm', fontSize: 17),
              const Spacer(),
              if (_totalPages > 1)
                Text('Trang $_page/$_totalPages',
                    style: const TextStyle(color: AppColors.textLight)),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _reviews.isEmpty
                  ? const AdminEmptyState(message: 'Chưa có đánh giá nào')
                  : RefreshIndicator(
                      onRefresh: () => _load(),
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                        itemCount: _reviews.length,
                        itemBuilder: (context, index) => _ReviewCard(
                          review: asMap(_reviews[index]),
                          onDelete: _delete,
                        ),
                      ),
                    ),
        ),
        if (_totalPages > 1)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed:
                          _page <= 1 ? null : () => _load(page: _page - 1),
                      icon: const Icon(Icons.chevron_left),
                      label: const Text('Trước'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _page >= _totalPages
                          ? null
                          : () => _load(page: _page + 1),
                      icon: const Icon(Icons.chevron_right),
                      label: const Text('Sau'),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final JsonMap review;
  final Future<void> Function(JsonMap review) onDelete;

  const _ReviewCard({required this.review, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final product = asMap(review['product']);
    final user = asMap(review['user']);
    final rating = intValue(review['rating']);

    return BorderedCard(
      margin: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ProductImage(
                  imageUrl: product['imageUrl']?.toString(),
                  width: 52,
                  height: 52),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BoldItalicText(product['name']?.toString() ?? 'Sản phẩm',
                        fontSize: 14, maxLines: 2),
                    Text(user['fullName']?.toString() ?? 'Ẩn danh',
                        style: const TextStyle(
                            color: AppColors.textLight, fontSize: 12)),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: AppColors.accent),
                onPressed: () => onDelete(review),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: List.generate(5, (i) {
              return Icon(i < rating ? Icons.star : Icons.star_border,
                  size: 18, color: Colors.amber);
            }),
          ),
          if ((review['comment']?.toString().isNotEmpty ?? false)) ...[
            const SizedBox(height: 8),
            Text(review['comment'].toString()),
          ],
          const SizedBox(height: 6),
          Text(displayDate(review['createdAt']),
              style: const TextStyle(color: AppColors.textLight, fontSize: 12)),
        ],
      ),
    );
  }
}
