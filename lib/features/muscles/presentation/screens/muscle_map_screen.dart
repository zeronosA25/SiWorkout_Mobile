import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_error_state.dart';
import '../../../../shared/widgets/app_loading_state.dart';
import '../../controllers/muscle_map_controller.dart';
import '../widgets/body_map_figure.dart';

/// Peta Tubuh: siluet visual dan pilihan otot dari API.
class MuscleMapScreen extends StatelessWidget {
  const MuscleMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MuscleMapController>();

    return Obx(() {
      final error = controller.error.value;
      if (error != null) {
        return ListView(
          padding: AppSpacing.page,
          children: <Widget>[
            const SizedBox(height: AppSpacing.xxl),
            AppErrorState(
              message: error.message,
              onRetry: () => controller.load(refresh: true),
            ),
          ],
        );
      }

      if (controller.isLoading.value && controller.muscles.isEmpty) {
        return const Center(
          child: AppLoadingState(message: 'Memuat otot...'),
        );
      }

      if (controller.muscles.isEmpty) {
        return const Center(
          child: AppEmptyState(
            icon: Icons.accessibility_new,
            title: 'Belum ada data otot',
            message: 'Data otot belum tersedia. Coba lagi nanti.',
          ),
        );
      }

      final selected = controller.selectedMuscle;
      final textTheme = Theme.of(context).textTheme;

      return ListView(
        padding: AppSpacing.page,
        children: <Widget>[
          Text('Peta Tubuh', style: textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: _BodyColumn(
                  label: 'DEPAN',
                  front: true,
                  highlightedSlug: selected?.slug,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _BodyColumn(
                  label: 'BELAKANG',
                  front: false,
                  highlightedSlug: selected?.slug,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'Pilih bagian otot yang ingin dilatih:',
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              for (final muscle in controller.muscles)
                AppChip(
                  label: muscle.name,
                  selected: selected?.slug == muscle.slug,
                  onTap: () => controller.selectMuscle(muscle),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: 'Mulai Latihan',
            icon: Icons.arrow_forward,
            onPressed: selected == null
                ? null
                : () {
                    Get.toNamed<void>(
                      AppRoutes.movementList,
                      parameters: <String, String>{'slug': selected.slug},
                    );
                  },
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      );
    });
  }
}

class _BodyColumn extends StatelessWidget {
  const _BodyColumn({
    required this.label,
    required this.front,
    required this.highlightedSlug,
  });

  final String label;
  final bool front;
  final String? highlightedSlug;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: <Widget>[
        Text(
          label,
          style: textTheme.labelSmall?.copyWith(
            color: AppColors.textSecondary,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        AspectRatio(
          aspectRatio: 0.48,
          child: BodyMapFigure(
            front: front,
            highlightedSlug: highlightedSlug,
          ),
        ),
      ],
    );
  }
}
