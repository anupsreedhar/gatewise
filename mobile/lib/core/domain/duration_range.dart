class DurationRange {
  const DurationRange({
    required this.minimumSeconds,
    required this.maximumSeconds,
  }) : assert(minimumSeconds >= 0),
       assert(maximumSeconds >= minimumSeconds);

  final int minimumSeconds;
  final int maximumSeconds;

  factory DurationRange.fromJson(Map<String, dynamic> json) {
    return DurationRange(
      minimumSeconds: json['minimumSeconds'] as int,
      maximumSeconds: json['maximumSeconds'] as int,
    );
  }

  Map<String, dynamic> toJson() => {
    'minimumSeconds': minimumSeconds,
    'maximumSeconds': maximumSeconds,
  };
}
