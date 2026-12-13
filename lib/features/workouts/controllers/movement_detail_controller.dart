import 'dart:async';

import 'package:get/get.dart';

import '../../../core/errors/app_exception.dart';
import '../../../data/models/movement_summary.dart';
import '../../../data/models/movement_type.dart';
import '../../../data/models/workout_detail.dart';
import '../../../data/repositories/muscle_repository.dart';
import '../../../data/repositories/workout_repository.dart';

/// State halaman Detail Gerakan.
///
/// Controller terikat pada satu route/slug. Navigasi sebelumnya/berikutnya
/// dilakukan dengan mengganti route, bukan memutasi slug di controller ini.
class MovementDetailController extends GetxController {
  MovementDetailController({
    required WorkoutRepository workoutRepository,
    required MuscleRepository muscleRepository,
    required String slug,
    required this.filter,
  })  : _workoutRepository = workoutRepository,
        _muscleRepository = muscleRepository,
        slug = slug.trim() {
    detail.value = _workoutRepository.cachedWorkout(this.slug);
  }

  final WorkoutRepository _workoutRepository;
  final MuscleRepository _muscleRepository;

  final String slug;

  /// Filter Gym/Home yang aktif saat detail dibuka. `unknown` berarti tanpa
  /// konteks filter; navigasi memakai seluruh gerakan otot.
  final MovementType filter;

  final Rxn<WorkoutDetail> detail = Rxn<WorkoutDetail>();
  final RxBool isLoading = false.obs;
  final Rxn<AppException> error = Rxn<AppException>();
  final Rxn<List<MovementSummary>> siblings = Rxn<List<MovementSummary>>();
  final RxBool isSiblingsLoading = false.obs;

  MovementType? get activeFilter {
    return switch (filter) {
      MovementType.gym || MovementType.home => filter,
      MovementType.unknown => null,
    };
  }

  MovementSummary? get previous {
    final list = siblings.value;
    if (list == null) {
      return null;
    }
    final index = _indexOfCurrent(list);
    return index > 0 ? list[index - 1] : null;
  }

  MovementSummary? get next {
    final list = siblings.value;
    if (list == null) {
      return null;
    }
    final index = _indexOfCurrent(list);
    if (index < 0 || index >= list.length - 1) {
      return null;
    }
    return list[index + 1];
  }

  bool get hasSiblings => siblings.value != null;

  @override
  void onInit() {
    super.onInit();
    unawaited(load());
  }

  Future<void> load({bool refresh = false}) async {
    error.value = null;

    if (slug.isEmpty) {
      error.value = const AppException(kind: ErrorKind.invalidResponse);
      isLoading.value = false;
      return;
    }

    isLoading.value = detail.value == null;

    try {
      final value = await _workoutRepository.fetchWorkout(
        slug,
        refresh: refresh,
      );
      if (isClosed) {
        return;
      }
      detail.value = value;
      unawaited(loadSiblings());
    } on AppException catch (exception) {
      if (!isClosed) {
        error.value = exception;
      }
    } catch (_) {
      if (!isClosed) {
        error.value = const AppException(kind: ErrorKind.unknown);
      }
    } finally {
      if (!isClosed) {
        isLoading.value = false;
      }
    }
  }

  Future<void> retry() => load(refresh: true);

  Future<void> loadSiblings() async {
    final current = detail.value;
    final muscleSlug = current?.muscleGroup?.slug;
    if (current == null || muscleSlug == null || muscleSlug.isEmpty) {
      siblings.value = null;
      return;
    }

    isSiblingsLoading.value = true;
    try {
      final muscle = await _muscleRepository.fetchMuscle(muscleSlug);
      if (isClosed) {
        return;
      }
      siblings.value = List<MovementSummary>.unmodifiable(
        _scopeSiblings(muscle.workouts, current.slug),
      );
    } catch (_) {
      // Kegagalan sibling tidak boleh menggagalkan detail utama. Bar navigasi
      // cukup disembunyikan ketika daftar sibling tidak tersedia.
      if (!isClosed) {
        siblings.value = null;
      }
    } finally {
      if (!isClosed) {
        isSiblingsLoading.value = false;
      }
    }
  }

  List<MovementSummary> _scopeSiblings(
    List<MovementSummary> all,
    String currentSlug,
  ) {
    final active = activeFilter;
    if (active == null) {
      return all;
    }

    final filtered = all
        .where((movement) => movement.type == active)
        .toList(growable: false);
    if (filtered.any((movement) => movement.slug == currentSlug)) {
      return filtered;
    }

    // Filter tidak cocok dengan gerakan yang sedang dibuka (misalnya deep
    // link manual). Fallback ke seluruh gerakan otot agar navigasi tetap
    // bermakna.
    return all;
  }

  int _indexOfCurrent(List<MovementSummary> list) {
    return list.indexWhere((movement) => movement.slug == slug);
  }
}
