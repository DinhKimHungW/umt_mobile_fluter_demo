import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../../config/constants.dart';
import '../../config/theme.dart';
import '../../models/order.dart';
import '../../services/api_service.dart';
import '../../widgets/common_widgets.dart';

/// Review screen — lets user rate each product in a completed shop order.
class ReviewScreen extends StatefulWidget {
  final ShopOrder order;
  const ReviewScreen({super.key, required this.order});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  // Per-product rating & comment state
  final Map<String, double> _ratings = {};
  final Map<String, TextEditingController> _commentCtrls = {};
  final Set<String> _alreadyReviewed = {};
  bool _loading = false;
  bool _fetching = true;

  @override
  void initState() {
    super.initState();
    // Initialize default rating for each product
    for (final item in widget.order.items) {
      final pid = item.productId;
      if (pid != null && !_ratings.containsKey(pid)) {
        _ratings[pid] = 5;
        _commentCtrls[pid] = TextEditingController();
      }
    }
    _loadExistingReviews();
  }

  Future<void> _loadExistingReviews() async {
    try {
      final res =
          await ApiService.get(ApiConstants.orderReviews(widget.order.id));
      final List data = res['data'] ?? [];
      for (final r in data) {
        _alreadyReviewed.add(r['productId'] as String);
      }
    } catch (_) {}
    if (mounted) setState(() => _fetching = false);
  }

  @override
  void dispose() {
    for (final ctrl in _commentCtrls.values) {
      ctrl.dispose();
    }
    super.dispose();
  }

  /// Unique products that haven't been reviewed yet
  List<ShopOrderItem> get _reviewableItems {
    final seen = <String>{};
    return widget.order.items.where((item) {
      final pid = item.productId;
      if (pid == null || seen.contains(pid) || _alreadyReviewed.contains(pid)) {
        return false;
      }
      seen.add(pid);
      return true;
    }).toList();
  }

  Future<void> _submitAll() async {
    final items = _reviewableItems;
    if (items.isEmpty) return;
    setState(() => _loading = true);

    int success = 0;
    for (final item in items) {
      final pid = item.productId!;
      try {
        await ApiService.post(ApiConstants.createReview, body: {
          'productId': pid,
          'orderId': widget.order.id,
          'rating': (_ratings[pid] ?? 5).toInt(),
          'comment': _commentCtrls[pid]?.text.trim() ?? '',
        });
        success++;
        _alreadyReviewed.add(pid);
      } catch (_) {}
    }

    setState(() => _loading = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đã đánh giá $success/${items.length} sản phẩm!'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _reviewableItems;

    return Scaffold(
      appBar: AppBar(
        title: const BoldItalicText('Đánh giá sản phẩm',
            fontSize: 18, color: AppColors.white),
      ),
      body: _fetching
          ? const Center(child: CircularProgressIndicator())
          : items.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle_outline,
                          size: 64, color: AppColors.success),
                      SizedBox(height: 12),
                      BoldItalicText('Bạn đã đánh giá tất cả sản phẩm!',
                          fontSize: 16),
                    ],
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 16),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          final pid = item.productId!;
                          return BorderedCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Product name
                                Row(
                                  children: [
                                    if (item.imageUrl != null &&
                                        item.imageUrl!.isNotEmpty)
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.network(
                                          ApiConstants.imageProxy(
                                              item.imageUrl!),
                                          width: 48,
                                          height: 48,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                              Container(
                                                  width: 48,
                                                  height: 48,
                                                  color: Colors.grey[200],
                                                  child: const Icon(Icons.image,
                                                      color: Colors.grey)),
                                        ),
                                      ),
                                    if (item.imageUrl != null &&
                                        item.imageUrl!.isNotEmpty)
                                      const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(item.displayName,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 15)),
                                          Text('x${item.quantity}',
                                              style: const TextStyle(
                                                  fontSize: 12,
                                                  color: AppColors.textLight)),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                // Star rating
                                Center(
                                  child: RatingBar.builder(
                                    initialRating: _ratings[pid] ?? 5,
                                    minRating: 1,
                                    allowHalfRating: false,
                                    itemCount: 5,
                                    itemSize: 36,
                                    itemPadding: const EdgeInsets.symmetric(
                                        horizontal: 2),
                                    itemBuilder: (_, __) => const Icon(
                                        Icons.star,
                                        color: Colors.amber),
                                    onRatingUpdate: (v) =>
                                        setState(() => _ratings[pid] = v),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Center(
                                  child: Text(
                                    _ratingLabel(_ratings[pid] ?? 5),
                                    style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primary),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                // Comment
                                TextFormField(
                                  controller: _commentCtrls[pid],
                                  maxLines: 3,
                                  maxLength: 300,
                                  decoration: InputDecoration(
                                    hintText: 'Nhận xét về sản phẩm...',
                                    border: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(10)),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(
                                          color: AppColors.primary, width: 2),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 10),
                                  ),
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    // Submit button
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      child: PillButton(
                        text: 'Gửi đánh giá (${items.length} sản phẩm)',
                        width: double.infinity,
                        onPressed: _submitAll,
                        isLoading: _loading,
                      ),
                    ),
                  ],
                ),
    );
  }

  String _ratingLabel(double rating) {
    if (rating >= 5) return 'Tuyệt vời!';
    if (rating >= 4) return 'Rất tốt';
    if (rating >= 3) return 'Bình thường';
    if (rating >= 2) return 'Không tốt lắm';
    return 'Rất tệ';
  }
}
