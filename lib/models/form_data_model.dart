class FormDataModel {
  final String id;
  final String title;
  final String description;
  final String? imageBase64;
  final DateTime createdAt;
  final bool synced;

  FormDataModel({
    required this.id,
    required this.title,
    required this.description,
    this.imageBase64,
    required this.createdAt,
    this.synced = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'imageBase64': imageBase64,
      'createdAt': createdAt.toIso8601String(),
      'synced': synced,
    };
  }

  factory FormDataModel.fromMap(Map<String, dynamic> map) {
    return FormDataModel(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String,
      imageBase64: map['imageBase64'] as String?,
      createdAt: DateTime.parse(map['createdAt']),
      synced: map['synced'] as bool,
    );
  }

  FormDataModel copyWith({
    String? id,
    String? title,
    String? description,
    String? imageBase64,
    DateTime? createdAt,
    bool? synced,
  }) {
    return FormDataModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      imageBase64: imageBase64 ?? this.imageBase64,
      createdAt: createdAt ?? this.createdAt,
      synced: synced ?? this.synced,
    );
  }

  // Para enviar al backend sin campos internos
  Map<String, dynamic> toBackendMap() {
    return {
      'title': title,
      'description': description,
      'imageBase64': imageBase64,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'FormDataModel(id: $id, title: "$title", synced: $synced)';
  }
}
