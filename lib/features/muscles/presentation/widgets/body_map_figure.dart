import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Bagian tubuh yang dapat di-highlight pada siluet.
enum BodyRegion { chest, shoulders, back, arms, abs, legs, none }

/// Memetakan slug otot API ke bagian siluet.
///
/// Slug yang tidak dikenal tetap dapat dipilih lewat grid; siluet hanya tidak
/// menampilkan highlight.
BodyRegion bodyRegionForSlug(String? slug) {
  switch (slug?.trim().toLowerCase()) {
    case 'dada':
      return BodyRegion.chest;
    case 'bahu':
      return BodyRegion.shoulders;
    case 'punggung':
      return BodyRegion.back;
    case 'lengan':
      return BodyRegion.arms;
    case 'perut':
      return BodyRegion.abs;
    case 'kaki':
      return BodyRegion.legs;
    default:
      return BodyRegion.none;
  }
}

/// Siluet tubuh depan/belakang tanpa aset gambar.
class BodyMapFigure extends StatelessWidget {
  const BodyMapFigure({
    required this.front,
    this.highlightedSlug,
    super.key,
  });

  final bool front;
  final String? highlightedSlug;

  @override
  Widget build(BuildContext context) {
    final label =
        front ? 'Siluet tubuh tampak depan' : 'Siluet tubuh tampak belakang';

    return Semantics(
      image: true,
      label: label,
      child: CustomPaint(
        painter: _BodyPainter(
          front: front,
          region: bodyRegionForSlug(highlightedSlug),
        ),
      ),
    );
  }
}

class _BodyPainter extends CustomPainter {
  _BodyPainter({required this.front, required this.region});

  final bool front;
  final BodyRegion region;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;
    final base = Paint()..color = AppColors.textSecondary.withOpacity(0.38);
    final highlight = Paint()..color = AppColors.primary;

    Paint paintFor(BodyRegion target) {
      return region == target ? highlight : base;
    }

    void box(
      double x,
      double y,
      double boxWidth,
      double boxHeight,
      double radius,
      Paint paint,
    ) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            x * width,
            y * height,
            boxWidth * width,
            boxHeight * height,
          ),
          Radius.circular(radius * width),
        ),
        paint,
      );
    }

    canvas.drawCircle(
      Offset(width * 0.5, height * 0.07),
      width * 0.065,
      base,
    );
    box(0.46, 0.115, 0.08, 0.035, 0.02, base);

    box(0.08, 0.22, 0.09, 0.27, 0.045, paintFor(BodyRegion.arms));
    box(0.83, 0.22, 0.09, 0.27, 0.045, paintFor(BodyRegion.arms));

    box(0.17, 0.15, 0.16, 0.06, 0.03, paintFor(BodyRegion.shoulders));
    box(0.67, 0.15, 0.16, 0.06, 0.03, paintFor(BodyRegion.shoulders));

    if (front) {
      box(0.34, 0.15, 0.16, 0.09, 0.03, paintFor(BodyRegion.chest));
      box(0.50, 0.15, 0.16, 0.09, 0.03, paintFor(BodyRegion.chest));
      box(0.36, 0.25, 0.28, 0.17, 0.035, paintFor(BodyRegion.abs));
    } else {
      box(0.34, 0.15, 0.32, 0.27, 0.04, paintFor(BodyRegion.back));
    }

    box(0.34, 0.43, 0.32, 0.07, 0.03, base);
    box(0.35, 0.50, 0.14, 0.43, 0.05, paintFor(BodyRegion.legs));
    box(0.51, 0.50, 0.14, 0.43, 0.05, paintFor(BodyRegion.legs));
  }

  @override
  bool shouldRepaint(covariant _BodyPainter oldDelegate) {
    return oldDelegate.front != front || oldDelegate.region != region;
  }
}
