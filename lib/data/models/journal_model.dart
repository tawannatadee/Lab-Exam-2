import 'package:json_annotation/json_annotation.dart';
import 'package:flutter/foundation.dart';
import '../../domain/entities/journal.dart';

part 'journal_model.g.dart';

@JsonSerializable()
class JournalModel {
  @JsonKey(name: 'id')
  final String id;

  @JsonKey(name: 'title')
  final String title;

  @JsonKey(name: 'content')
  final String content;

  @JsonKey(name: 'summary')
  final String summary;

  @JsonKey(name: 'image_path')
  final String imagePath;

  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  @JsonKey(name: 'tags', defaultValue: [])
  final List<String> tags;

  @JsonKey(name: 'is_offline', defaultValue: true)
  final bool isOffline;

  const JournalModel({
    required this.id,
    required this.title,
    required this.content,
    required this.summary,
    required this.imagePath,
    required this.createdAt,
    required this.updatedAt,
    this.tags = const [],
    this.isOffline = true,
  });

  factory JournalModel.fromJson(Map<String, dynamic> json) =>
      _$JournalModelFromJson(json);

  Map<String, dynamic> toJson() => _$JournalModelToJson(this);

  factory JournalModel.fromEntity(Journal entity) {
    debugPrint(
      'JournalModel.fromEntity: input tags = ${entity.tags}',
    ); // Debug logging
    return JournalModel(
      id: entity.id,
      title: entity.title,
      content: entity.content,
      summary: entity.summary,
      imagePath: entity.imagePath,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      tags: entity.tags,
      isOffline: entity.isOffline,
    );
  }

  Journal toEntity() {
    debugPrint('JournalModel.toEntity: output tags = $tags'); // Debug logging
    return Journal(
      id: id,
      title: title,
      content: content,
      summary: summary,
      imagePath: imagePath,
      createdAt: createdAt,
      updatedAt: updatedAt,
      tags: tags,
      isOffline: isOffline,
    );
  }

  // For database operations
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'summary': summary,
      'image_path': imagePath,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'tags': tags.join(','),
      'is_offline': isOffline ? 1 : 0,
    };
  }

  factory JournalModel.fromMap(Map<String, dynamic> map) {
    return JournalModel(
      id: map['id'] as String,
      title: map['title'] as String,
      content: map['content'] as String,
      summary: map['summary'] as String? ?? '',
      imagePath: map['image_path'] as String? ?? '',
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      tags: (map['tags'] as String? ?? '')
          .split(',')
          .where((t) => t.isNotEmpty)
          .toList(),
      isOffline: (map['is_offline'] as int? ?? 1) == 1,
    );
  }

  JournalModel copyWith({
    String? id,
    String? title,
    String? content,
    String? summary,
    String? imagePath,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? tags,
    bool? isOffline,
  }) {
    return JournalModel(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      summary: summary ?? this.summary,
      imagePath: imagePath ?? this.imagePath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      tags: tags ?? this.tags,
      isOffline: isOffline ?? this.isOffline,
    );
  }

  @override
  String toString() {
    return 'JournalModel(id: $id, title: $title, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JournalModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
