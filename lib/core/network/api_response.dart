/// Bentuk respons API yang sudah dinormalisasi oleh [EnvelopeAdapter].
class ApiResponse<T> {
  const ApiResponse({required this.data, this.meta, this.message});

  final T data;
  final Map<String, dynamic>? meta;
  final String? message;
}
