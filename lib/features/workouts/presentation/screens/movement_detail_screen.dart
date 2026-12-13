import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../data/models/movement_summary.dart';
import '../../../../data/models/workout_detail.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_error_state.dart';
import '../../../../shared/widgets/app_loading_state.dart';
import '../../../../shared/widgets/app_rich_content.dart';
import '../../../../shared/widgets/app_top_bar.dart';
import '../../controllers/movement_detail_controller.dart';
import '../widgets/movement_media_section.dart';
import '../widgets/movement_navigation_bar.dart';

/// Halaman Detail Gerakan.
///
/// Route detail diganti (bukan ditumpuk) saat pengguna memilih gerakan
/// sebelumnya/berikutnya, sehingga URL selalu mencerminkan slug aktif dan
/// tombol back kembali ke Daftar Gerakan.
class MovementDetailScreen extends StatefulWidget {
  const MovementDetailScreen({this.playerBuilder, super.key});

  /// Seam pengujian agar platform view player tidak perlu dibangun.
  final Widget Function(String videoId)? playerBuilder;

  @override
  State<MovementDetailScreen> createState() => _MovementDetailScreenState();
}

class _MovementDetailScreenState extends State<MovementDetailScreen> {
  late final String _controllerTag;

  @override
  void initState() {
    super.initState();
    // Tangkap sekali. Setelah route diganti, Get.parameters berubah dan layar
    // lama tidak boleh mengambil controller milik route baru.
    _controllerTag = Get.parameters['slug'] ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MovementDetailController>(tag: _controllerTag);

    return Obx(() {
      final detail = controller.detail.value;
      final error = controller.error.value;

      return Scaffold(
        appBar: AppTopBar(
          title: detail?.title ?? 'Detail Gerakan',
          showBack: true,
        ),
        body: SafeArea(
          top: false,
          child: _buildBody(controller, detail, error),
        ),
        bottomNavigationBar: detail != null && controller.hasSiblings
            ? MovementNavigationBar(
                hasPrevious: controller.previous != null,
                hasNext: controller.next != null,
                onPrevious: () => _openSibling(controller.previous, controller),
                onNext: () => _openSibling(controller.next, controller),
              )
            : null,
      );
    });
  }

  Widget _buildBody(
    MovementDetailController controller,
    WorkoutDetail? detail,
    AppException? error,
  ) {
    if (error != null) {
      return Center(
        child: SingleChildScrollView(
          child: AppErrorState(
            title: error.kind == ErrorKind.notFound
                ? 'Gerakan tidak ditemukan'
                : 'Terjadi kesalahan',
            message: error.message,
            onRetry: () => controller.retry(),
          ),
        ),
      );
    }

    if (controller.isLoading.value && detail == null) {
      return const Center(
        child: AppLoadingState(message: 'Memuat detail gerakan...'),
      );
    }

    if (detail == null) {
      return const Center(
        child: AppEmptyState(
          icon: Icons.fitness_center,
          title: 'Gerakan tidak ditemukan',
        ),
      );
    }

    final hasMedia = detail.hasVideo || detail.hasImage;
    final hasAnyContent = hasMedia ||
        detail.hasDescription ||
        detail.hasGuide ||
        detail.hasCommonMistakes;

    if (!hasAnyContent) {
      return const Center(
        child: AppEmptyState(
          icon: Icons.fitness_center,
          title: 'Detail gerakan belum tersedia',
        ),
      );
    }

    return SingleChildScrollView(
      key: ValueKey<String>(detail.slug),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.xxl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (hasMedia) ...<Widget>[
            MovementMediaSection(
              workout: detail,
              playerBuilder: widget.playerBuilder,
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
          if (detail.hasDescription) ...<Widget>[
            const _SectionTitle('Deskripsi'),
            const SizedBox(height: AppSpacing.xs),
            Text(
              detail.description!,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
          if (detail.hasDescription && detail.hasGuide) const _SectionDivider(),
          if (detail.hasGuide) ...<Widget>[
            const _SectionTitle('Langkah-langkah'),
            const SizedBox(height: AppSpacing.xs),
            AppRichContent(html: detail.guideHtml!),
          ],
          if (detail.hasCommonMistakes) ...<Widget>[
            if (detail.hasDescription || detail.hasGuide)
              const _SectionDivider(),
            Row(
              children: <Widget>[
                const Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.primary,
                  size: 24,
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  'Kesalahan Umum',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              child: AppRichContent(html: detail.commonMistakesHtml!),
            ),
          ],
        ],
      ),
    );
  }

  void _openSibling(
    MovementSummary? target,
    MovementDetailController controller,
  ) {
    if (target == null) {
      return;
    }

    Get.offNamed<void>(
      // Route selalu diganti agar URL mencerminkan slug aktif dan halaman
      // detail tidak menumpuk.
      AppRoutes.movementDetailPath(
        target.slug,
        type: controller.activeFilter?.apiValue,
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium,
    );
  }
}

class _SectionDivider extends StatelessWidget {
  const _SectionDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Divider(
        height: 1,
        thickness: 1,
        color: AppColors.border,
      ),
    );
  }
}
