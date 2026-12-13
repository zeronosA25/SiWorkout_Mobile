import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../data/models/movement_summary.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_network_image.dart';

/// Kartu ringkasan gerakan pada daftar gerakan.
///
/// Kartu dapat membuka halaman Detail Gerakan. Tidak ada chevron karena
/// affordance tap sudah ditandai oleh [AppCard].
class MovementCard extends StatelessWidget {
  const MovementCard({
    required this.movement,
    required this.muscleName,
    this.onTap,
    super.key,
  });

  final MovementSummary movement;
  final String muscleName;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      onTap: onTap,
      child: Row(
        children: <Widget>[
          AppNetworkImage(
            url: movement.imageUrl,
            width: 76,
            height: 76,
            semanticLabel: movement.title,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  movement.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  'Target: $muscleName',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
