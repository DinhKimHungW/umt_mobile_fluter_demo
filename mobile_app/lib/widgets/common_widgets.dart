import 'package:flutter/material.dart';
import '../../config/constants.dart';
import '../../config/theme.dart';

/// Bold Italic text style utility (dùng ~80% trong app)
class BoldItalicText extends StatelessWidget {
  final String text;
  final double fontSize;
  final Color color;
  final TextAlign? textAlign;
  final int? maxLines;

  const BoldItalicText(
    this.text, {
    super.key,
    this.fontSize = 16,
    this.color = AppColors.primary,
    this.textAlign,
    this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: maxLines != null ? TextOverflow.ellipsis : null,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
        fontStyle: FontStyle.italic,
        color: color,
      ),
    );
  }
}

/// Card có viền Xanh Navy đặc trưng
class BorderedCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderWidth;
  final VoidCallback? onTap;

  const BorderedCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderWidth = 2,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: padding ?? const EdgeInsets.all(12),
      child: child,
    );

    return Card(
      margin: margin ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      clipBehavior: Clip.antiAlias,
      color: AppColors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.primary, width: borderWidth),
      ),
      child: onTap == null
          ? content
          : InkWell(
              onTap: onTap,
              child: content,
            ),
    );
  }
}

/// Pill-shape button
class PillButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final Color textColor;
  final double? width;
  final bool isLoading;
  final double fontSize;

  const PillButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.backgroundColor = AppColors.primary,
    this.textColor = AppColors.white,
    this.width,
    this.isLoading = false,
    this.fontSize = 16,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: 48,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: textColor,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
        ),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: AppColors.white),
              )
            : BoldItalicText(text, color: textColor, fontSize: fontSize),
      ),
    );
  }
}

/// Product image with placeholder — shows first image from comma-separated URLs
class ProductImage extends StatelessWidget {
  final String? imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double borderRadius;

  const ProductImage({
    super.key,
    this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = 8,
  });

  String? get _firstUrl {
    if (imageUrl == null || imageUrl!.trim().isEmpty) return null;
    final first = imageUrl!.split(',').first.trim();
    if (first.isEmpty) return null;
    // Proxy external URLs through backend to avoid CORS on Flutter web
    if (first.startsWith('http')) {
      return ApiConstants.imageProxy(first);
    }
    return first;
  }

  @override
  Widget build(BuildContext context) {
    final url = _firstUrl;
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: url != null
          ? Image.network(
              url,
              width: width,
              height: height,
              fit: fit,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return Container(
                  width: width,
                  height: height,
                  color: AppColors.background,
                  child: const Center(
                      child: CircularProgressIndicator(strokeWidth: 2)),
                );
              },
              errorBuilder: (_, __, ___) => _placeholder(),
            )
          : _placeholder(),
    );
  }

  Widget _placeholder() {
    return Container(
      width: width,
      height: height,
      color: AppColors.background,
      child: const Icon(Icons.image_outlined,
          size: 40, color: AppColors.textLight),
    );
  }
}

/// Status badge
class StatusBadge extends StatelessWidget {
  final String status;
  final String? text;
  final Color? color;

  const StatusBadge({super.key, this.status = '', this.text, this.color});

  Color get _autoColor {
    switch (status.toUpperCase()) {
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

  String get _autoLabel {
    switch (status.toUpperCase()) {
      case 'PLACED':
        return 'Đã đặt';
      case 'PREPARING':
        return 'Đang chuẩn bị';
      case 'READY':
        return 'Sẵn sàng';
      case 'COMPLETED':
        return 'Hoàn tất';
      case 'CANCELLED':
        return 'Đã hủy';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = color ?? _autoColor;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c),
      ),
      child: Text(
        text ?? _autoLabel,
        style: TextStyle(color: c, fontSize: 12, fontWeight: FontWeight.w700),
      ),
    );
  }
}
