import 'dart:convert';
import 'package:flutter/material.dart';
import '../apps/constants.dart';

class BrandingImageBox extends StatelessWidget {
  final String? base64Data;
  final String placeholderLabel;
  final IconData placeholderIcon;
  final double width;
  final double height;
  final VoidCallback? onTap;
  final BoxFit fit;

  const BrandingImageBox({
    super.key,
    required this.base64Data,
    required this.placeholderLabel,
    required this.placeholderIcon,
    this.width = 110,
    this.height = 76,
    this.onTap,
    this.fit = BoxFit.contain,
  });

  @override
  Widget build(BuildContext context) {
    Widget child;
    if (base64Data != null && base64Data!.isNotEmpty) {
      try {
        final bytes = base64Decode(base64Data!);
        child = ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.memory(bytes, fit: fit, width: width, height: height),
        );
      } catch (_) {
        child = _buildPlaceholder();
      }
    } else {
      child = _buildPlaceholder();
    }

    final container = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppConstants.borderColor,
          width: 1.2,
        ),
      ),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(6),
      child: child,
    );

    if (onTap == null) return container;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: container,
    );
  }

  Widget _buildPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(placeholderIcon, size: 22, color: AppConstants.textSecondary),
        const SizedBox(height: 4),
        Text(
          placeholderLabel,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 10.5,
            color: AppConstants.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
