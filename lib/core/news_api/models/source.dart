class Source {
  final String id;
  final String name;

  const Source({required this.id, required this.name});

  factory Source.fromJson(Map<String, dynamic> json) => Source(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
      );
}