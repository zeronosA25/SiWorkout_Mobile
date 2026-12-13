import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_error_state.dart';
import '../../../../shared/widgets/app_loading_state.dart';
import '../../../../shared/widgets/app_top_bar.dart';
import '../../controllers/movement_list_controller.dart';
import '../widgets/movement_card.dart';
import '../widgets/movement_type_filter.dart';

/// Daftar gerakan untuk satu otot dengan filter Gym/Home.
class MovementListScreen extends StatelessWidget {
  const MovementListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MovementListController>();

    return Obx(
      () => Scaffold(
        appBar: AppTopBar(
          title: controller.muscleName ?? 'Daftar Gerakan',
          showBack: true,
        ),
        body: SafeArea(
          top: false,
          child: _buildBody(context, controller),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    MovementListController controller,
  ) {
    final error = controller.error.value;
    if (error != null) {
      return Center(
        child: SingleChildScrollView(
          child: AppErrorState(
            message: error.message,
            onRetry: () => controller.load(refresh: true),
          ),
        ),
      );
    }

    if (controller.isLoading.value && controller.detail.value == null) {
      return const Center(
        child: AppLoadingState(message: 'Memuat gerakan...'),
      );
    }

    final detail = controller.detail.value;
    if (detail == null) {
      return const Center(
        child: AppEmptyState(
          icon: Icons.fitness_center,
          title: 'Gerakan tidak ditemukan',
        ),
      );
    }

    final movements = controller.filteredMovements;
    final muscleName = detail.name;

    return Column(
      children: <Widget>[
        Padding(
          padding: AppSpacing.page,
          child: MovementTypeFilter(
            selected: controller.filter.value,
            onChanged: controller.setFilter,
          ),
        ),
        Expanded(
          child: movements.isEmpty
              ? Center(
                  child: SingleChildScrollView(
                    child: AppEmptyState(
                      icon: Icons.fitness_center,
                      title: 'Belum ada gerakan',
                      message:
                          'Belum ada gerakan ${controller.filter.value.name} '
                          'untuk otot $muscleName.',
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    AppSpacing.md,
                  ),
                  itemCount: movements.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: AppSpacing.xs),
                  itemBuilder: (context, index) {
                    final movement = movements[index];
                    return MovementCard(
                      movement: movement,
                      muscleName: muscleName,
                      onTap: () => Get.toNamed<void>(
                        AppRoutes.movementDetailPath(
                          movement.slug,
                          type: controller.filter.value.apiValue,
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
