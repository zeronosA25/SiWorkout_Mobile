import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';

/// Gambar jaringan dengan placeholder untuk URL yang tidak dapat dipakai.
///
/// Hanya URL absolut http/https yang dirender. Endpoint detail otot saat ini
/// mengembalikan path relatif, sehingga UI menampilkan placeholder tanpa
/// menyusun ulang URL di klien.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    this.url,
    this.width,
    this.height,
    this.borderRadius = AppRadius.smallRadius,
    this.fallbackIcon = Icons.fitness_center,
    this.semanticLabel,
    super.key,
  });

  final String? url;
  final double? width;
  final double? height;
  final BorderRadius borderRadius;
  final IconData fallbackIcon;
  final String? semanticLabel;

  String? get _renderableUrl {
    final value = url?.trim();
    if (value == null || value.isEmpty) {
      return null;
    }
    final uri = Uri.tryParse(value);
    if (uri == null || !uri.hasScheme) {
      return null;
    }
    if (uri.scheme != 'http' && uri.scheme != 'https') {
      return null;
    }
    return value;
  }

  @override
  Widget build(BuildContext context) {
    final resolved = _renderableUrl;
    final placeholder = Container(
      width: width,
      height: height,
      color: AppColors.surfaceAlt,
      alignment: Alignment.center,
      child: Icon(
        fallbackIcon,
        color: AppColors.textSecondary,
        size: 28,
      ),
    );

    final content = resolved == null
        ? placeholder
        : Image.network(
            resolved,
            width: width,
            height: height,
            fit: BoxFit.cover,
            semanticLabel: semanticLabel,
            errorBuilder: (context, error, stackTrace) => placeholder,
            loadingBuilder: (context, child, progress) {
              if (progress == null) {
                return child;
              }
              return placeholder;
            },
          );

    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        width: width,
        height: height,
        child: content,
      ),
    );
  }
}
