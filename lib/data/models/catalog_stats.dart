/// Statistik katalog yang ditampilkan di Beranda.
class CatalogStats {
  const CatalogStats({
    required this.totalMovements,
    required this.totalMuscles,
    required this.totalSchedules,
  });

  /// Jumlah workout yang dikembalikan endpoint detail otot.
  ///
  /// Endpoint sudah memfilter `is_published`, jadi nilai ini tidak menghitung
  /// gerakan unpublished.
  final int totalMovements;
  final int totalMuscles;
  final int totalSchedules;
}
