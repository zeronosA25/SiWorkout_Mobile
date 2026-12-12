/// Tipe latihan yang dikenal aplikasi.
///
/// Schema Laravel hanya mendukung `gym` dan `home`. Nilai lain dipetakan ke
/// [unknown] agar respons baru tidak membuat aplikasi gagal total.
enum MovementType {
  gym,
  home,
  unknown;

  static MovementType fromJson(Object? value) {
    return switch (value) {
      'gym' => MovementType.gym,
      'home' => MovementType.home,
      _ => MovementType.unknown,
    };
  }

  /// Nilai yang dipakai API untuk tipe yang dikenal.
  String? get apiValue {
    return switch (this) {
      MovementType.gym => 'gym',
      MovementType.home => 'home',
      MovementType.unknown => null,
    };
  }
}
