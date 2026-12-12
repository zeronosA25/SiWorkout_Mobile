import 'dart:async';

import 'package:get/get.dart';

import '../../../core/errors/app_exception.dart';
import '../../../data/models/catalog_stats.dart';
import '../../../data/repositories/catalog_repository.dart';

/// State Beranda.
class HomeController extends GetxController {
  HomeController({required CatalogRepository repository})
      : _repository = repository;

  final CatalogRepository _repository;

  final RxBool isLoading = true.obs;
  final Rxn<CatalogStats> stats = Rxn<CatalogStats>();
  final Rxn<AppException> error = Rxn<AppException>();

  @override
  void onInit() {
    super.onInit();
    unawaited(load());
  }

  Future<void> load({bool refresh = false}) async {
    isLoading.value = true;
    error.value = null;

    try {
      stats.value = await _repository.loadStats(refresh: refresh);
    } on AppException catch (exception) {
      error.value = exception;
    } catch (_) {
      error.value = const AppException(kind: ErrorKind.unknown);
    } finally {
      isLoading.value = false;
    }
  }
}
