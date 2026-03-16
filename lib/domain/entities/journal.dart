import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

class Journal extends Equatable {
  final String id;
  final String title;
  final String content;
  final String summary;
  final String imagePath;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<String> tags;
  final bool isOffline;

  Journal({
    required this.id,
    required this.title,
    required this.content,
    required this.summary,
    required this.imagePath,
    required this.createdAt,
    required this.updatedAt,
    this.tags = const [],
    this.isOffline = true,
  }) {
    debugPrint('Journal created with tags: $tags'); // Debug logging
  }

  @override
  List<Object?> get props => [
    id,
    title,
    content,
    summary,
    imagePath,
    createdAt,
    updatedAt,
    tags,
    isOffline,
  ];

  Journal copyWith({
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
    return Journal(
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
    return 'Journal(id: $id, title: $title, createdAt: $createdAt)';
  }
}
