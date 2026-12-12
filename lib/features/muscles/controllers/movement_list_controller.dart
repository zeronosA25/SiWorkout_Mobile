import 'dart:async';

import 'package:get/get.dart';

import '../../../core/errors/app_exception.dart';
import '../../../data/models/movement_summary.dart';
import '../../../data/models/movement_type.dart';
import '../../../data/models/muscle_detail.dart';
import '../../../data/repositories/muscle_repository.dart';

/// State daftar gerakan untuk satu otot.
class MovementListController extends GetxController {
  MovementListController({
    required MuscleRepository repository,
    required String slug,
  })  : _repository = repository,
        slug = slug.trim();

  final MuscleRepository _repository;
  final String slug;

  final Rxn<MuscleDetail> detail = Rxn<MuscleDetail>();
  final Rx<MovementType> filter = MovementType.gym.obs;
  final RxBool isLoading = true.obs;
  final Rxn<AppException> error = Rxn<AppException>();

  String? get muscleName => detail.value?.name;

  List<MovementSummary> get filteredMovements {
    final current = detail.value;
    if (current == null) {
      return const <MovementSummary>[];
    }
    return current.workouts
        .where((movement) => movement.type == filter.value)
        .toList(growable: false);
  }

  @override
  void onInit() {
    super.onInit();
    unawaited(load());
  }

  Future<void> load({bool refresh = false}) async {
    isLoading.value = true;
    error.value = null;

    if (slug.isEmpty) {
      error.value = const AppException(kind: ErrorKind.invalidResponse);
      isLoading.value = false;
      return;
    }

    try {
      detail.value = await _repository.fetchMuscle(slug, refresh: refresh);
    } on AppException catch (exception) {
      error.value = exception;
    } catch (_) {
      error.value = const AppException(kind: ErrorKind.unknown);
    } finally {
      isLoading.value = false;
    }
  }

  void setFilter(MovementType value) {
    if (filter.value == value) {
      return;
    }
    filter.value = value;
  }
}
