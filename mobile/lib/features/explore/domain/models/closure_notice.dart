class ClosureNotice {
  const ClosureNotice({
    required this.id,
    required this.crossingId,
    required this.message,
    required this.createdAt,
  });

  final String id;
  final String crossingId;
  final String message;
  final DateTime createdAt;

  factory ClosureNotice.fromJson(Map<String, dynamic> json) => ClosureNotice(
    id: json['id'] as String,
    crossingId: json['crossingId'] as String,
    message: json['message'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}
