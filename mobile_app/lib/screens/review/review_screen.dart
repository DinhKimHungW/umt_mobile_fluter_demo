import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';
import '../../widgets/common_widgets.dart';

class ReviewScreen extends StatefulWidget {
  final String orderId;
  final String orderType; // 'shop' or 'canteen'
  const ReviewScreen({super.key, required this.orderId, required this.orderType});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  double _rating = 5;
  final _commentCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    try {
      await ApiService.post('/orders/${widget.orderType}/${widget.orderId}/review', body: {
        'rating': _rating.toInt(),
        'comment': _commentCtrl.text.trim(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đánh giá thành công!'), backgroundColor: AppColors.success),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e'), backgroundColor: AppColors.accent),
        );
      }
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const BoldItalicText('Đánh giá', fontSize: 20, color: AppColors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Center(child: BoldItalicText('Bạn cảm thấy thế nào?', fontSize: 20)),
          const SizedBox(height: 24),
          Center(
            child: RatingBar.builder(
              initialRating: _rating,
              minRating: 1,
              direction: Axis.horizontal,
              allowHalfRating: false,
              itemCount: 5,
              itemSize: 44,
              itemPadding: const EdgeInsets.symmetric(horizontal: 4),
              itemBuilder: (context, _) => const Icon(Icons.star, color: Colors.amber),
              onRatingUpdate: (v) => setState(() => _rating = v),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              _ratingLabel,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primary),
            ),
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _commentCtrl,
            maxLines: 5,
            maxLength: 300,
            decoration: InputDecoration(
              hintText: 'Chia sẻ trải nghiệm của bạn...',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.primary, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 24),
          PillButton(
            text: 'Gửi đánh giá',
            width: double.infinity,
            onPressed: () => _submit(),
            isLoading: _loading,
          ),
        ],
      ),
    );
  }

  String get _ratingLabel {
    if (_rating >= 5) return 'Tuyệt vời!';
    if (_rating >= 4) return 'Rất tốt';
    if (_rating >= 3) return 'Bình thường';
    if (_rating >= 2) return 'Không tốt lắm';
    return 'Rất tệ';
  }
}
