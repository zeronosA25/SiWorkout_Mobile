import 'dart:async';

import 'package:get/get.dart';

import '../../../core/errors/app_exception.dart';
import '../../../data/models/muscle.dart';
import '../../../data/repositories/muscle_repository.dart';

/// State Peta Tubuh.
class MuscleMapController extends GetxController {
  MuscleMapController({required MuscleRepository repository})
      : _repository = repository;

  final MuscleRepository _repository;

  final RxList<Muscle> muscles = <Muscle>[].obs;
  final RxnString selectedSlug = RxnString();
  final RxBool isLoading = true.obs;
  final Rxn<AppException> error = Rxn<AppException>();

  Muscle? get selectedMuscle {
    final slug = selectedSlug.value;
    if (slug == null) {
      return null;
    }
    for (final muscle in muscles) {
      if (muscle.slug == slug) {
        return muscle;
      }
    }
    return null;
  }

  @override
  void onInit() {
    super.onInit();
    unawaited(load());
  }

  Future<void> load({bool refresh = false}) async {
    isLoading.value = true;
    error.value = null;

    try {
      final result = await _repository.fetchMuscles(refresh: refresh);
      muscles.assignAll(result);
      final current = selectedSlug.value;
      if (result.isEmpty) {
        selectedSlug.value = null;
      } else if (current == null ||
          !result.any((muscle) => muscle.slug == current)) {
        selectedSlug.value = result.first.slug;
      }
    } on AppException catch (exception) {
      error.value = exception;
    } catch (_) {
      error.value = const AppException(kind: ErrorKind.unknown);
    } finally {
      isLoading.value = false;
    }
  }

  void selectMuscle(Muscle muscle) {
    if (selectedSlug.value == muscle.slug) {
      return;
    }
    selectedSlug.value = muscle.slug;
  }
}
