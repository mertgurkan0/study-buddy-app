import 'package:flutter/foundation.dart';

/// Domain model representing a study set.
///
/// A study set is a collection of term/definition pairs that users
/// can study and quiz themselves on.
@immutable
class StudySet {
  const StudySet({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    this.itemCount = 0,
  });

  /// Unique identifier for the study set.
  final int id;

  /// Title of the study set.
  final String title;

  /// When the study set was created.
  final DateTime createdAt;

  /// When the study set was last updated.
  final DateTime updatedAt;

  /// Number of items in this study set.
  final int itemCount;

  /// Creates a copy with the given fields replaced.
  StudySet copyWith({
    int? id,
    String? title,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? itemCount,
  }) {
    return StudySet(
      id: id ?? this.id,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      itemCount: itemCount ?? this.itemCount,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StudySet &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt &&
          itemCount == other.itemCount;

  @override
  int get hashCode =>
      id.hashCode ^
      title.hashCode ^
      createdAt.hashCode ^
      updatedAt.hashCode ^
      itemCount.hashCode;

  @override
  String toString() => 'StudySet(id: $id, title: $title, itemCount: $itemCount)';
}
