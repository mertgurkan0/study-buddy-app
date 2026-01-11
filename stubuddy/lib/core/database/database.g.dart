// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $StudySetsTable extends StudySets
    with TableInfo<$StudySetsTable, StudySet> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StudySetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 100),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [id, title, createdAt, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'study_sets';
  @override
  VerificationContext validateIntegrity(Insertable<StudySet> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StudySet map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StudySet(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $StudySetsTable createAlias(String alias) {
    return $StudySetsTable(attachedDatabase, alias);
  }
}

class StudySet extends DataClass implements Insertable<StudySet> {
  /// Primary key - auto-incrementing integer
  final int id;

  /// Title of the study set (1-100 characters)
  final String title;

  /// Timestamp when the study set was created
  final DateTime createdAt;

  /// Timestamp when the study set was last updated
  final DateTime updatedAt;
  const StudySet(
      {required this.id,
      required this.title,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  StudySetsCompanion toCompanion(bool nullToAbsent) {
    return StudySetsCompanion(
      id: Value(id),
      title: Value(title),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory StudySet.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StudySet(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  StudySet copyWith(
          {int? id, String? title, DateTime? createdAt, DateTime? updatedAt}) =>
      StudySet(
        id: id ?? this.id,
        title: title ?? this.title,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  StudySet copyWithCompanion(StudySetsCompanion data) {
    return StudySet(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StudySet(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StudySet &&
          other.id == this.id &&
          other.title == this.title &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class StudySetsCompanion extends UpdateCompanion<StudySet> {
  final Value<int> id;
  final Value<String> title;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const StudySetsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  StudySetsCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : title = Value(title);
  static Insertable<StudySet> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  StudySetsCompanion copyWith(
      {Value<int>? id,
      Value<String>? title,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt}) {
    return StudySetsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StudySetsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $StudyItemsTable extends StudyItems
    with TableInfo<$StudyItemsTable, StudyItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StudyItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _studySetIdMeta =
      const VerificationMeta('studySetId');
  @override
  late final GeneratedColumn<int> studySetId = GeneratedColumn<int>(
      'study_set_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES study_sets (id) ON DELETE CASCADE'));
  static const VerificationMeta _termMeta = const VerificationMeta('term');
  @override
  late final GeneratedColumn<String> term = GeneratedColumn<String>(
      'term', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 200),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _definitionMeta =
      const VerificationMeta('definition');
  @override
  late final GeneratedColumn<String> definition = GeneratedColumn<String>(
      'definition', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 500),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _isFavoriteMeta =
      const VerificationMeta('isFavorite');
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
      'is_favorite', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_favorite" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _correctCountMeta =
      const VerificationMeta('correctCount');
  @override
  late final GeneratedColumn<int> correctCount = GeneratedColumn<int>(
      'correct_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _incorrectCountMeta =
      const VerificationMeta('incorrectCount');
  @override
  late final GeneratedColumn<int> incorrectCount = GeneratedColumn<int>(
      'incorrect_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        studySetId,
        term,
        definition,
        isFavorite,
        correctCount,
        incorrectCount
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'study_items';
  @override
  VerificationContext validateIntegrity(Insertable<StudyItem> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('study_set_id')) {
      context.handle(
          _studySetIdMeta,
          studySetId.isAcceptableOrUnknown(
              data['study_set_id']!, _studySetIdMeta));
    } else if (isInserting) {
      context.missing(_studySetIdMeta);
    }
    if (data.containsKey('term')) {
      context.handle(
          _termMeta, term.isAcceptableOrUnknown(data['term']!, _termMeta));
    } else if (isInserting) {
      context.missing(_termMeta);
    }
    if (data.containsKey('definition')) {
      context.handle(
          _definitionMeta,
          definition.isAcceptableOrUnknown(
              data['definition']!, _definitionMeta));
    } else if (isInserting) {
      context.missing(_definitionMeta);
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
          _isFavoriteMeta,
          isFavorite.isAcceptableOrUnknown(
              data['is_favorite']!, _isFavoriteMeta));
    }
    if (data.containsKey('correct_count')) {
      context.handle(
          _correctCountMeta,
          correctCount.isAcceptableOrUnknown(
              data['correct_count']!, _correctCountMeta));
    }
    if (data.containsKey('incorrect_count')) {
      context.handle(
          _incorrectCountMeta,
          incorrectCount.isAcceptableOrUnknown(
              data['incorrect_count']!, _incorrectCountMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StudyItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StudyItem(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      studySetId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}study_set_id'])!,
      term: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}term'])!,
      definition: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}definition'])!,
      isFavorite: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_favorite'])!,
      correctCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}correct_count'])!,
      incorrectCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}incorrect_count'])!,
    );
  }

  @override
  $StudyItemsTable createAlias(String alias) {
    return $StudyItemsTable(attachedDatabase, alias);
  }
}

class StudyItem extends DataClass implements Insertable<StudyItem> {
  /// Primary key - auto-incrementing integer
  final int id;

  /// Foreign key reference to the parent study set.
  /// Cascade delete: items are deleted when their study set is deleted.
  final int studySetId;

  /// The term to learn (1-200 characters)
  final String term;

  /// The definition/answer for the term (1-500 characters)
  final String definition;

  /// Whether this item is marked as a favorite for focused study
  final bool isFavorite;

  /// Count of correct answers during quizzes
  final int correctCount;

  /// Count of incorrect answers during quizzes
  final int incorrectCount;
  const StudyItem(
      {required this.id,
      required this.studySetId,
      required this.term,
      required this.definition,
      required this.isFavorite,
      required this.correctCount,
      required this.incorrectCount});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['study_set_id'] = Variable<int>(studySetId);
    map['term'] = Variable<String>(term);
    map['definition'] = Variable<String>(definition);
    map['is_favorite'] = Variable<bool>(isFavorite);
    map['correct_count'] = Variable<int>(correctCount);
    map['incorrect_count'] = Variable<int>(incorrectCount);
    return map;
  }

  StudyItemsCompanion toCompanion(bool nullToAbsent) {
    return StudyItemsCompanion(
      id: Value(id),
      studySetId: Value(studySetId),
      term: Value(term),
      definition: Value(definition),
      isFavorite: Value(isFavorite),
      correctCount: Value(correctCount),
      incorrectCount: Value(incorrectCount),
    );
  }

  factory StudyItem.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StudyItem(
      id: serializer.fromJson<int>(json['id']),
      studySetId: serializer.fromJson<int>(json['studySetId']),
      term: serializer.fromJson<String>(json['term']),
      definition: serializer.fromJson<String>(json['definition']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      correctCount: serializer.fromJson<int>(json['correctCount']),
      incorrectCount: serializer.fromJson<int>(json['incorrectCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'studySetId': serializer.toJson<int>(studySetId),
      'term': serializer.toJson<String>(term),
      'definition': serializer.toJson<String>(definition),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'correctCount': serializer.toJson<int>(correctCount),
      'incorrectCount': serializer.toJson<int>(incorrectCount),
    };
  }

  StudyItem copyWith(
          {int? id,
          int? studySetId,
          String? term,
          String? definition,
          bool? isFavorite,
          int? correctCount,
          int? incorrectCount}) =>
      StudyItem(
        id: id ?? this.id,
        studySetId: studySetId ?? this.studySetId,
        term: term ?? this.term,
        definition: definition ?? this.definition,
        isFavorite: isFavorite ?? this.isFavorite,
        correctCount: correctCount ?? this.correctCount,
        incorrectCount: incorrectCount ?? this.incorrectCount,
      );
  StudyItem copyWithCompanion(StudyItemsCompanion data) {
    return StudyItem(
      id: data.id.present ? data.id.value : this.id,
      studySetId:
          data.studySetId.present ? data.studySetId.value : this.studySetId,
      term: data.term.present ? data.term.value : this.term,
      definition:
          data.definition.present ? data.definition.value : this.definition,
      isFavorite:
          data.isFavorite.present ? data.isFavorite.value : this.isFavorite,
      correctCount: data.correctCount.present
          ? data.correctCount.value
          : this.correctCount,
      incorrectCount: data.incorrectCount.present
          ? data.incorrectCount.value
          : this.incorrectCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StudyItem(')
          ..write('id: $id, ')
          ..write('studySetId: $studySetId, ')
          ..write('term: $term, ')
          ..write('definition: $definition, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('correctCount: $correctCount, ')
          ..write('incorrectCount: $incorrectCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, studySetId, term, definition, isFavorite,
      correctCount, incorrectCount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StudyItem &&
          other.id == this.id &&
          other.studySetId == this.studySetId &&
          other.term == this.term &&
          other.definition == this.definition &&
          other.isFavorite == this.isFavorite &&
          other.correctCount == this.correctCount &&
          other.incorrectCount == this.incorrectCount);
}

class StudyItemsCompanion extends UpdateCompanion<StudyItem> {
  final Value<int> id;
  final Value<int> studySetId;
  final Value<String> term;
  final Value<String> definition;
  final Value<bool> isFavorite;
  final Value<int> correctCount;
  final Value<int> incorrectCount;
  const StudyItemsCompanion({
    this.id = const Value.absent(),
    this.studySetId = const Value.absent(),
    this.term = const Value.absent(),
    this.definition = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.correctCount = const Value.absent(),
    this.incorrectCount = const Value.absent(),
  });
  StudyItemsCompanion.insert({
    this.id = const Value.absent(),
    required int studySetId,
    required String term,
    required String definition,
    this.isFavorite = const Value.absent(),
    this.correctCount = const Value.absent(),
    this.incorrectCount = const Value.absent(),
  })  : studySetId = Value(studySetId),
        term = Value(term),
        definition = Value(definition);
  static Insertable<StudyItem> custom({
    Expression<int>? id,
    Expression<int>? studySetId,
    Expression<String>? term,
    Expression<String>? definition,
    Expression<bool>? isFavorite,
    Expression<int>? correctCount,
    Expression<int>? incorrectCount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (studySetId != null) 'study_set_id': studySetId,
      if (term != null) 'term': term,
      if (definition != null) 'definition': definition,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (correctCount != null) 'correct_count': correctCount,
      if (incorrectCount != null) 'incorrect_count': incorrectCount,
    });
  }

  StudyItemsCompanion copyWith(
      {Value<int>? id,
      Value<int>? studySetId,
      Value<String>? term,
      Value<String>? definition,
      Value<bool>? isFavorite,
      Value<int>? correctCount,
      Value<int>? incorrectCount}) {
    return StudyItemsCompanion(
      id: id ?? this.id,
      studySetId: studySetId ?? this.studySetId,
      term: term ?? this.term,
      definition: definition ?? this.definition,
      isFavorite: isFavorite ?? this.isFavorite,
      correctCount: correctCount ?? this.correctCount,
      incorrectCount: incorrectCount ?? this.incorrectCount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (studySetId.present) {
      map['study_set_id'] = Variable<int>(studySetId.value);
    }
    if (term.present) {
      map['term'] = Variable<String>(term.value);
    }
    if (definition.present) {
      map['definition'] = Variable<String>(definition.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (correctCount.present) {
      map['correct_count'] = Variable<int>(correctCount.value);
    }
    if (incorrectCount.present) {
      map['incorrect_count'] = Variable<int>(incorrectCount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StudyItemsCompanion(')
          ..write('id: $id, ')
          ..write('studySetId: $studySetId, ')
          ..write('term: $term, ')
          ..write('definition: $definition, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('correctCount: $correctCount, ')
          ..write('incorrectCount: $incorrectCount')
          ..write(')'))
        .toString();
  }
}

class $UserProgressTable extends UserProgress
    with TableInfo<$UserProgressTable, UserProgressData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _totalPointsMeta =
      const VerificationMeta('totalPoints');
  @override
  late final GeneratedColumn<int> totalPoints = GeneratedColumn<int>(
      'total_points', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _currentStreakMeta =
      const VerificationMeta('currentStreak');
  @override
  late final GeneratedColumn<int> currentStreak = GeneratedColumn<int>(
      'current_streak', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _lastStudyDateMeta =
      const VerificationMeta('lastStudyDate');
  @override
  late final GeneratedColumn<DateTime> lastStudyDate =
      GeneratedColumn<DateTime>('last_study_date', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, totalPoints, currentStreak, lastStudyDate];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_progress';
  @override
  VerificationContext validateIntegrity(Insertable<UserProgressData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('total_points')) {
      context.handle(
          _totalPointsMeta,
          totalPoints.isAcceptableOrUnknown(
              data['total_points']!, _totalPointsMeta));
    }
    if (data.containsKey('current_streak')) {
      context.handle(
          _currentStreakMeta,
          currentStreak.isAcceptableOrUnknown(
              data['current_streak']!, _currentStreakMeta));
    }
    if (data.containsKey('last_study_date')) {
      context.handle(
          _lastStudyDateMeta,
          lastStudyDate.isAcceptableOrUnknown(
              data['last_study_date']!, _lastStudyDateMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserProgressData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserProgressData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      totalPoints: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}total_points'])!,
      currentStreak: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}current_streak'])!,
      lastStudyDate: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_study_date']),
    );
  }

  @override
  $UserProgressTable createAlias(String alias) {
    return $UserProgressTable(attachedDatabase, alias);
  }
}

class UserProgressData extends DataClass
    implements Insertable<UserProgressData> {
  /// Primary key - auto-incrementing integer
  final int id;

  /// Total accumulated points (XP) from quiz performance
  final int totalPoints;

  /// Current consecutive days streak
  final int currentStreak;

  /// Date of the last completed study session (nullable if never studied)
  final DateTime? lastStudyDate;
  const UserProgressData(
      {required this.id,
      required this.totalPoints,
      required this.currentStreak,
      this.lastStudyDate});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['total_points'] = Variable<int>(totalPoints);
    map['current_streak'] = Variable<int>(currentStreak);
    if (!nullToAbsent || lastStudyDate != null) {
      map['last_study_date'] = Variable<DateTime>(lastStudyDate);
    }
    return map;
  }

  UserProgressCompanion toCompanion(bool nullToAbsent) {
    return UserProgressCompanion(
      id: Value(id),
      totalPoints: Value(totalPoints),
      currentStreak: Value(currentStreak),
      lastStudyDate: lastStudyDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastStudyDate),
    );
  }

  factory UserProgressData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserProgressData(
      id: serializer.fromJson<int>(json['id']),
      totalPoints: serializer.fromJson<int>(json['totalPoints']),
      currentStreak: serializer.fromJson<int>(json['currentStreak']),
      lastStudyDate: serializer.fromJson<DateTime?>(json['lastStudyDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'totalPoints': serializer.toJson<int>(totalPoints),
      'currentStreak': serializer.toJson<int>(currentStreak),
      'lastStudyDate': serializer.toJson<DateTime?>(lastStudyDate),
    };
  }

  UserProgressData copyWith(
          {int? id,
          int? totalPoints,
          int? currentStreak,
          Value<DateTime?> lastStudyDate = const Value.absent()}) =>
      UserProgressData(
        id: id ?? this.id,
        totalPoints: totalPoints ?? this.totalPoints,
        currentStreak: currentStreak ?? this.currentStreak,
        lastStudyDate:
            lastStudyDate.present ? lastStudyDate.value : this.lastStudyDate,
      );
  UserProgressData copyWithCompanion(UserProgressCompanion data) {
    return UserProgressData(
      id: data.id.present ? data.id.value : this.id,
      totalPoints:
          data.totalPoints.present ? data.totalPoints.value : this.totalPoints,
      currentStreak: data.currentStreak.present
          ? data.currentStreak.value
          : this.currentStreak,
      lastStudyDate: data.lastStudyDate.present
          ? data.lastStudyDate.value
          : this.lastStudyDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserProgressData(')
          ..write('id: $id, ')
          ..write('totalPoints: $totalPoints, ')
          ..write('currentStreak: $currentStreak, ')
          ..write('lastStudyDate: $lastStudyDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, totalPoints, currentStreak, lastStudyDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserProgressData &&
          other.id == this.id &&
          other.totalPoints == this.totalPoints &&
          other.currentStreak == this.currentStreak &&
          other.lastStudyDate == this.lastStudyDate);
}

class UserProgressCompanion extends UpdateCompanion<UserProgressData> {
  final Value<int> id;
  final Value<int> totalPoints;
  final Value<int> currentStreak;
  final Value<DateTime?> lastStudyDate;
  const UserProgressCompanion({
    this.id = const Value.absent(),
    this.totalPoints = const Value.absent(),
    this.currentStreak = const Value.absent(),
    this.lastStudyDate = const Value.absent(),
  });
  UserProgressCompanion.insert({
    this.id = const Value.absent(),
    this.totalPoints = const Value.absent(),
    this.currentStreak = const Value.absent(),
    this.lastStudyDate = const Value.absent(),
  });
  static Insertable<UserProgressData> custom({
    Expression<int>? id,
    Expression<int>? totalPoints,
    Expression<int>? currentStreak,
    Expression<DateTime>? lastStudyDate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (totalPoints != null) 'total_points': totalPoints,
      if (currentStreak != null) 'current_streak': currentStreak,
      if (lastStudyDate != null) 'last_study_date': lastStudyDate,
    });
  }

  UserProgressCompanion copyWith(
      {Value<int>? id,
      Value<int>? totalPoints,
      Value<int>? currentStreak,
      Value<DateTime?>? lastStudyDate}) {
    return UserProgressCompanion(
      id: id ?? this.id,
      totalPoints: totalPoints ?? this.totalPoints,
      currentStreak: currentStreak ?? this.currentStreak,
      lastStudyDate: lastStudyDate ?? this.lastStudyDate,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (totalPoints.present) {
      map['total_points'] = Variable<int>(totalPoints.value);
    }
    if (currentStreak.present) {
      map['current_streak'] = Variable<int>(currentStreak.value);
    }
    if (lastStudyDate.present) {
      map['last_study_date'] = Variable<DateTime>(lastStudyDate.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserProgressCompanion(')
          ..write('id: $id, ')
          ..write('totalPoints: $totalPoints, ')
          ..write('currentStreak: $currentStreak, ')
          ..write('lastStudyDate: $lastStudyDate')
          ..write(')'))
        .toString();
  }
}

class $SessionHistoryTable extends SessionHistory
    with TableInfo<$SessionHistoryTable, SessionHistoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _studySetIdMeta =
      const VerificationMeta('studySetId');
  @override
  late final GeneratedColumn<int> studySetId = GeneratedColumn<int>(
      'study_set_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES study_sets (id) ON DELETE CASCADE'));
  static const VerificationMeta _completedAtMeta =
      const VerificationMeta('completedAt');
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
      'completed_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _correctAnswersMeta =
      const VerificationMeta('correctAnswers');
  @override
  late final GeneratedColumn<int> correctAnswers = GeneratedColumn<int>(
      'correct_answers', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _totalQuestionsMeta =
      const VerificationMeta('totalQuestions');
  @override
  late final GeneratedColumn<int> totalQuestions = GeneratedColumn<int>(
      'total_questions', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, studySetId, completedAt, correctAnswers, totalQuestions];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_history';
  @override
  VerificationContext validateIntegrity(Insertable<SessionHistoryData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('study_set_id')) {
      context.handle(
          _studySetIdMeta,
          studySetId.isAcceptableOrUnknown(
              data['study_set_id']!, _studySetIdMeta));
    } else if (isInserting) {
      context.missing(_studySetIdMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
          _completedAtMeta,
          completedAt.isAcceptableOrUnknown(
              data['completed_at']!, _completedAtMeta));
    }
    if (data.containsKey('correct_answers')) {
      context.handle(
          _correctAnswersMeta,
          correctAnswers.isAcceptableOrUnknown(
              data['correct_answers']!, _correctAnswersMeta));
    } else if (isInserting) {
      context.missing(_correctAnswersMeta);
    }
    if (data.containsKey('total_questions')) {
      context.handle(
          _totalQuestionsMeta,
          totalQuestions.isAcceptableOrUnknown(
              data['total_questions']!, _totalQuestionsMeta));
    } else if (isInserting) {
      context.missing(_totalQuestionsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SessionHistoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionHistoryData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      studySetId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}study_set_id'])!,
      completedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}completed_at'])!,
      correctAnswers: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}correct_answers'])!,
      totalQuestions: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}total_questions'])!,
    );
  }

  @override
  $SessionHistoryTable createAlias(String alias) {
    return $SessionHistoryTable(attachedDatabase, alias);
  }
}

class SessionHistoryData extends DataClass
    implements Insertable<SessionHistoryData> {
  /// Primary key - auto-incrementing integer
  final int id;

  /// Foreign key reference to the study set used in this session.
  /// Cascade delete: sessions are deleted when their study set is deleted.
  final int studySetId;

  /// Timestamp when the quiz session was completed
  final DateTime completedAt;

  /// Number of correct answers in this session
  final int correctAnswers;

  /// Total number of questions in this session
  final int totalQuestions;
  const SessionHistoryData(
      {required this.id,
      required this.studySetId,
      required this.completedAt,
      required this.correctAnswers,
      required this.totalQuestions});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['study_set_id'] = Variable<int>(studySetId);
    map['completed_at'] = Variable<DateTime>(completedAt);
    map['correct_answers'] = Variable<int>(correctAnswers);
    map['total_questions'] = Variable<int>(totalQuestions);
    return map;
  }

  SessionHistoryCompanion toCompanion(bool nullToAbsent) {
    return SessionHistoryCompanion(
      id: Value(id),
      studySetId: Value(studySetId),
      completedAt: Value(completedAt),
      correctAnswers: Value(correctAnswers),
      totalQuestions: Value(totalQuestions),
    );
  }

  factory SessionHistoryData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionHistoryData(
      id: serializer.fromJson<int>(json['id']),
      studySetId: serializer.fromJson<int>(json['studySetId']),
      completedAt: serializer.fromJson<DateTime>(json['completedAt']),
      correctAnswers: serializer.fromJson<int>(json['correctAnswers']),
      totalQuestions: serializer.fromJson<int>(json['totalQuestions']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'studySetId': serializer.toJson<int>(studySetId),
      'completedAt': serializer.toJson<DateTime>(completedAt),
      'correctAnswers': serializer.toJson<int>(correctAnswers),
      'totalQuestions': serializer.toJson<int>(totalQuestions),
    };
  }

  SessionHistoryData copyWith(
          {int? id,
          int? studySetId,
          DateTime? completedAt,
          int? correctAnswers,
          int? totalQuestions}) =>
      SessionHistoryData(
        id: id ?? this.id,
        studySetId: studySetId ?? this.studySetId,
        completedAt: completedAt ?? this.completedAt,
        correctAnswers: correctAnswers ?? this.correctAnswers,
        totalQuestions: totalQuestions ?? this.totalQuestions,
      );
  SessionHistoryData copyWithCompanion(SessionHistoryCompanion data) {
    return SessionHistoryData(
      id: data.id.present ? data.id.value : this.id,
      studySetId:
          data.studySetId.present ? data.studySetId.value : this.studySetId,
      completedAt:
          data.completedAt.present ? data.completedAt.value : this.completedAt,
      correctAnswers: data.correctAnswers.present
          ? data.correctAnswers.value
          : this.correctAnswers,
      totalQuestions: data.totalQuestions.present
          ? data.totalQuestions.value
          : this.totalQuestions,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionHistoryData(')
          ..write('id: $id, ')
          ..write('studySetId: $studySetId, ')
          ..write('completedAt: $completedAt, ')
          ..write('correctAnswers: $correctAnswers, ')
          ..write('totalQuestions: $totalQuestions')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, studySetId, completedAt, correctAnswers, totalQuestions);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionHistoryData &&
          other.id == this.id &&
          other.studySetId == this.studySetId &&
          other.completedAt == this.completedAt &&
          other.correctAnswers == this.correctAnswers &&
          other.totalQuestions == this.totalQuestions);
}

class SessionHistoryCompanion extends UpdateCompanion<SessionHistoryData> {
  final Value<int> id;
  final Value<int> studySetId;
  final Value<DateTime> completedAt;
  final Value<int> correctAnswers;
  final Value<int> totalQuestions;
  const SessionHistoryCompanion({
    this.id = const Value.absent(),
    this.studySetId = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.correctAnswers = const Value.absent(),
    this.totalQuestions = const Value.absent(),
  });
  SessionHistoryCompanion.insert({
    this.id = const Value.absent(),
    required int studySetId,
    this.completedAt = const Value.absent(),
    required int correctAnswers,
    required int totalQuestions,
  })  : studySetId = Value(studySetId),
        correctAnswers = Value(correctAnswers),
        totalQuestions = Value(totalQuestions);
  static Insertable<SessionHistoryData> custom({
    Expression<int>? id,
    Expression<int>? studySetId,
    Expression<DateTime>? completedAt,
    Expression<int>? correctAnswers,
    Expression<int>? totalQuestions,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (studySetId != null) 'study_set_id': studySetId,
      if (completedAt != null) 'completed_at': completedAt,
      if (correctAnswers != null) 'correct_answers': correctAnswers,
      if (totalQuestions != null) 'total_questions': totalQuestions,
    });
  }

  SessionHistoryCompanion copyWith(
      {Value<int>? id,
      Value<int>? studySetId,
      Value<DateTime>? completedAt,
      Value<int>? correctAnswers,
      Value<int>? totalQuestions}) {
    return SessionHistoryCompanion(
      id: id ?? this.id,
      studySetId: studySetId ?? this.studySetId,
      completedAt: completedAt ?? this.completedAt,
      correctAnswers: correctAnswers ?? this.correctAnswers,
      totalQuestions: totalQuestions ?? this.totalQuestions,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (studySetId.present) {
      map['study_set_id'] = Variable<int>(studySetId.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (correctAnswers.present) {
      map['correct_answers'] = Variable<int>(correctAnswers.value);
    }
    if (totalQuestions.present) {
      map['total_questions'] = Variable<int>(totalQuestions.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionHistoryCompanion(')
          ..write('id: $id, ')
          ..write('studySetId: $studySetId, ')
          ..write('completedAt: $completedAt, ')
          ..write('correctAnswers: $correctAnswers, ')
          ..write('totalQuestions: $totalQuestions')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $StudySetsTable studySets = $StudySetsTable(this);
  late final $StudyItemsTable studyItems = $StudyItemsTable(this);
  late final $UserProgressTable userProgress = $UserProgressTable(this);
  late final $SessionHistoryTable sessionHistory = $SessionHistoryTable(this);
  late final Index idxStudyItemsStudySetId = Index(
      'idx_study_items_study_set_id',
      'CREATE INDEX idx_study_items_study_set_id ON study_items (study_set_id)');
  late final Index idxSessionHistoryStudySetId = Index(
      'idx_session_history_study_set_id',
      'CREATE INDEX idx_session_history_study_set_id ON session_history (study_set_id)');
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        studySets,
        studyItems,
        userProgress,
        sessionHistory,
        idxStudyItemsStudySetId,
        idxSessionHistoryStudySetId
      ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules(
        [
          WritePropagation(
            on: TableUpdateQuery.onTableName('study_sets',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('study_items', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('study_sets',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('session_history', kind: UpdateKind.delete),
            ],
          ),
        ],
      );
}

typedef $$StudySetsTableCreateCompanionBuilder = StudySetsCompanion Function({
  Value<int> id,
  required String title,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});
typedef $$StudySetsTableUpdateCompanionBuilder = StudySetsCompanion Function({
  Value<int> id,
  Value<String> title,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

final class $$StudySetsTableReferences
    extends BaseReferences<_$AppDatabase, $StudySetsTable, StudySet> {
  $$StudySetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$StudyItemsTable, List<StudyItem>>
      _studyItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
          db.studyItems,
          aliasName:
              $_aliasNameGenerator(db.studySets.id, db.studyItems.studySetId));

  $$StudyItemsTableProcessedTableManager get studyItemsRefs {
    final manager = $$StudyItemsTableTableManager($_db, $_db.studyItems)
        .filter((f) => f.studySetId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_studyItemsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$SessionHistoryTable, List<SessionHistoryData>>
      _sessionHistoryRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.sessionHistory,
              aliasName: $_aliasNameGenerator(
                  db.studySets.id, db.sessionHistory.studySetId));

  $$SessionHistoryTableProcessedTableManager get sessionHistoryRefs {
    final manager = $$SessionHistoryTableTableManager($_db, $_db.sessionHistory)
        .filter((f) => f.studySetId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_sessionHistoryRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$StudySetsTableFilterComposer
    extends Composer<_$AppDatabase, $StudySetsTable> {
  $$StudySetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> studyItemsRefs(
      Expression<bool> Function($$StudyItemsTableFilterComposer f) f) {
    final $$StudyItemsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.studyItems,
        getReferencedColumn: (t) => t.studySetId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StudyItemsTableFilterComposer(
              $db: $db,
              $table: $db.studyItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> sessionHistoryRefs(
      Expression<bool> Function($$SessionHistoryTableFilterComposer f) f) {
    final $$SessionHistoryTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.sessionHistory,
        getReferencedColumn: (t) => t.studySetId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SessionHistoryTableFilterComposer(
              $db: $db,
              $table: $db.sessionHistory,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$StudySetsTableOrderingComposer
    extends Composer<_$AppDatabase, $StudySetsTable> {
  $$StudySetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$StudySetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StudySetsTable> {
  $$StudySetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> studyItemsRefs<T extends Object>(
      Expression<T> Function($$StudyItemsTableAnnotationComposer a) f) {
    final $$StudyItemsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.studyItems,
        getReferencedColumn: (t) => t.studySetId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StudyItemsTableAnnotationComposer(
              $db: $db,
              $table: $db.studyItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> sessionHistoryRefs<T extends Object>(
      Expression<T> Function($$SessionHistoryTableAnnotationComposer a) f) {
    final $$SessionHistoryTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.sessionHistory,
        getReferencedColumn: (t) => t.studySetId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SessionHistoryTableAnnotationComposer(
              $db: $db,
              $table: $db.sessionHistory,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$StudySetsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $StudySetsTable,
    StudySet,
    $$StudySetsTableFilterComposer,
    $$StudySetsTableOrderingComposer,
    $$StudySetsTableAnnotationComposer,
    $$StudySetsTableCreateCompanionBuilder,
    $$StudySetsTableUpdateCompanionBuilder,
    (StudySet, $$StudySetsTableReferences),
    StudySet,
    PrefetchHooks Function({bool studyItemsRefs, bool sessionHistoryRefs})> {
  $$StudySetsTableTableManager(_$AppDatabase db, $StudySetsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StudySetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StudySetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StudySetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              StudySetsCompanion(
            id: id,
            title: title,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String title,
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              StudySetsCompanion.insert(
            id: id,
            title: title,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$StudySetsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {studyItemsRefs = false, sessionHistoryRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (studyItemsRefs) db.studyItems,
                if (sessionHistoryRefs) db.sessionHistory
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (studyItemsRefs)
                    await $_getPrefetchedData<StudySet, $StudySetsTable,
                            StudyItem>(
                        currentTable: table,
                        referencedTable:
                            $$StudySetsTableReferences._studyItemsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$StudySetsTableReferences(db, table, p0)
                                .studyItemsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.studySetId == item.id),
                        typedResults: items),
                  if (sessionHistoryRefs)
                    await $_getPrefetchedData<StudySet, $StudySetsTable,
                            SessionHistoryData>(
                        currentTable: table,
                        referencedTable: $$StudySetsTableReferences
                            ._sessionHistoryRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$StudySetsTableReferences(db, table, p0)
                                .sessionHistoryRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.studySetId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$StudySetsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $StudySetsTable,
    StudySet,
    $$StudySetsTableFilterComposer,
    $$StudySetsTableOrderingComposer,
    $$StudySetsTableAnnotationComposer,
    $$StudySetsTableCreateCompanionBuilder,
    $$StudySetsTableUpdateCompanionBuilder,
    (StudySet, $$StudySetsTableReferences),
    StudySet,
    PrefetchHooks Function({bool studyItemsRefs, bool sessionHistoryRefs})>;
typedef $$StudyItemsTableCreateCompanionBuilder = StudyItemsCompanion Function({
  Value<int> id,
  required int studySetId,
  required String term,
  required String definition,
  Value<bool> isFavorite,
  Value<int> correctCount,
  Value<int> incorrectCount,
});
typedef $$StudyItemsTableUpdateCompanionBuilder = StudyItemsCompanion Function({
  Value<int> id,
  Value<int> studySetId,
  Value<String> term,
  Value<String> definition,
  Value<bool> isFavorite,
  Value<int> correctCount,
  Value<int> incorrectCount,
});

final class $$StudyItemsTableReferences
    extends BaseReferences<_$AppDatabase, $StudyItemsTable, StudyItem> {
  $$StudyItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $StudySetsTable _studySetIdTable(_$AppDatabase db) =>
      db.studySets.createAlias(
          $_aliasNameGenerator(db.studyItems.studySetId, db.studySets.id));

  $$StudySetsTableProcessedTableManager get studySetId {
    final $_column = $_itemColumn<int>('study_set_id')!;

    final manager = $$StudySetsTableTableManager($_db, $_db.studySets)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_studySetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$StudyItemsTableFilterComposer
    extends Composer<_$AppDatabase, $StudyItemsTable> {
  $$StudyItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get term => $composableBuilder(
      column: $table.term, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get definition => $composableBuilder(
      column: $table.definition, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isFavorite => $composableBuilder(
      column: $table.isFavorite, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get correctCount => $composableBuilder(
      column: $table.correctCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get incorrectCount => $composableBuilder(
      column: $table.incorrectCount,
      builder: (column) => ColumnFilters(column));

  $$StudySetsTableFilterComposer get studySetId {
    final $$StudySetsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.studySetId,
        referencedTable: $db.studySets,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StudySetsTableFilterComposer(
              $db: $db,
              $table: $db.studySets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$StudyItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $StudyItemsTable> {
  $$StudyItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get term => $composableBuilder(
      column: $table.term, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get definition => $composableBuilder(
      column: $table.definition, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
      column: $table.isFavorite, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get correctCount => $composableBuilder(
      column: $table.correctCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get incorrectCount => $composableBuilder(
      column: $table.incorrectCount,
      builder: (column) => ColumnOrderings(column));

  $$StudySetsTableOrderingComposer get studySetId {
    final $$StudySetsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.studySetId,
        referencedTable: $db.studySets,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StudySetsTableOrderingComposer(
              $db: $db,
              $table: $db.studySets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$StudyItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StudyItemsTable> {
  $$StudyItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get term =>
      $composableBuilder(column: $table.term, builder: (column) => column);

  GeneratedColumn<String> get definition => $composableBuilder(
      column: $table.definition, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
      column: $table.isFavorite, builder: (column) => column);

  GeneratedColumn<int> get correctCount => $composableBuilder(
      column: $table.correctCount, builder: (column) => column);

  GeneratedColumn<int> get incorrectCount => $composableBuilder(
      column: $table.incorrectCount, builder: (column) => column);

  $$StudySetsTableAnnotationComposer get studySetId {
    final $$StudySetsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.studySetId,
        referencedTable: $db.studySets,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StudySetsTableAnnotationComposer(
              $db: $db,
              $table: $db.studySets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$StudyItemsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $StudyItemsTable,
    StudyItem,
    $$StudyItemsTableFilterComposer,
    $$StudyItemsTableOrderingComposer,
    $$StudyItemsTableAnnotationComposer,
    $$StudyItemsTableCreateCompanionBuilder,
    $$StudyItemsTableUpdateCompanionBuilder,
    (StudyItem, $$StudyItemsTableReferences),
    StudyItem,
    PrefetchHooks Function({bool studySetId})> {
  $$StudyItemsTableTableManager(_$AppDatabase db, $StudyItemsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StudyItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StudyItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StudyItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> studySetId = const Value.absent(),
            Value<String> term = const Value.absent(),
            Value<String> definition = const Value.absent(),
            Value<bool> isFavorite = const Value.absent(),
            Value<int> correctCount = const Value.absent(),
            Value<int> incorrectCount = const Value.absent(),
          }) =>
              StudyItemsCompanion(
            id: id,
            studySetId: studySetId,
            term: term,
            definition: definition,
            isFavorite: isFavorite,
            correctCount: correctCount,
            incorrectCount: incorrectCount,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int studySetId,
            required String term,
            required String definition,
            Value<bool> isFavorite = const Value.absent(),
            Value<int> correctCount = const Value.absent(),
            Value<int> incorrectCount = const Value.absent(),
          }) =>
              StudyItemsCompanion.insert(
            id: id,
            studySetId: studySetId,
            term: term,
            definition: definition,
            isFavorite: isFavorite,
            correctCount: correctCount,
            incorrectCount: incorrectCount,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$StudyItemsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({studySetId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (studySetId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.studySetId,
                    referencedTable:
                        $$StudyItemsTableReferences._studySetIdTable(db),
                    referencedColumn:
                        $$StudyItemsTableReferences._studySetIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$StudyItemsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $StudyItemsTable,
    StudyItem,
    $$StudyItemsTableFilterComposer,
    $$StudyItemsTableOrderingComposer,
    $$StudyItemsTableAnnotationComposer,
    $$StudyItemsTableCreateCompanionBuilder,
    $$StudyItemsTableUpdateCompanionBuilder,
    (StudyItem, $$StudyItemsTableReferences),
    StudyItem,
    PrefetchHooks Function({bool studySetId})>;
typedef $$UserProgressTableCreateCompanionBuilder = UserProgressCompanion
    Function({
  Value<int> id,
  Value<int> totalPoints,
  Value<int> currentStreak,
  Value<DateTime?> lastStudyDate,
});
typedef $$UserProgressTableUpdateCompanionBuilder = UserProgressCompanion
    Function({
  Value<int> id,
  Value<int> totalPoints,
  Value<int> currentStreak,
  Value<DateTime?> lastStudyDate,
});

class $$UserProgressTableFilterComposer
    extends Composer<_$AppDatabase, $UserProgressTable> {
  $$UserProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get totalPoints => $composableBuilder(
      column: $table.totalPoints, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get currentStreak => $composableBuilder(
      column: $table.currentStreak, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastStudyDate => $composableBuilder(
      column: $table.lastStudyDate, builder: (column) => ColumnFilters(column));
}

class $$UserProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $UserProgressTable> {
  $$UserProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get totalPoints => $composableBuilder(
      column: $table.totalPoints, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get currentStreak => $composableBuilder(
      column: $table.currentStreak,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastStudyDate => $composableBuilder(
      column: $table.lastStudyDate,
      builder: (column) => ColumnOrderings(column));
}

class $$UserProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserProgressTable> {
  $$UserProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get totalPoints => $composableBuilder(
      column: $table.totalPoints, builder: (column) => column);

  GeneratedColumn<int> get currentStreak => $composableBuilder(
      column: $table.currentStreak, builder: (column) => column);

  GeneratedColumn<DateTime> get lastStudyDate => $composableBuilder(
      column: $table.lastStudyDate, builder: (column) => column);
}

class $$UserProgressTableTableManager extends RootTableManager<
    _$AppDatabase,
    $UserProgressTable,
    UserProgressData,
    $$UserProgressTableFilterComposer,
    $$UserProgressTableOrderingComposer,
    $$UserProgressTableAnnotationComposer,
    $$UserProgressTableCreateCompanionBuilder,
    $$UserProgressTableUpdateCompanionBuilder,
    (
      UserProgressData,
      BaseReferences<_$AppDatabase, $UserProgressTable, UserProgressData>
    ),
    UserProgressData,
    PrefetchHooks Function()> {
  $$UserProgressTableTableManager(_$AppDatabase db, $UserProgressTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> totalPoints = const Value.absent(),
            Value<int> currentStreak = const Value.absent(),
            Value<DateTime?> lastStudyDate = const Value.absent(),
          }) =>
              UserProgressCompanion(
            id: id,
            totalPoints: totalPoints,
            currentStreak: currentStreak,
            lastStudyDate: lastStudyDate,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> totalPoints = const Value.absent(),
            Value<int> currentStreak = const Value.absent(),
            Value<DateTime?> lastStudyDate = const Value.absent(),
          }) =>
              UserProgressCompanion.insert(
            id: id,
            totalPoints: totalPoints,
            currentStreak: currentStreak,
            lastStudyDate: lastStudyDate,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$UserProgressTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $UserProgressTable,
    UserProgressData,
    $$UserProgressTableFilterComposer,
    $$UserProgressTableOrderingComposer,
    $$UserProgressTableAnnotationComposer,
    $$UserProgressTableCreateCompanionBuilder,
    $$UserProgressTableUpdateCompanionBuilder,
    (
      UserProgressData,
      BaseReferences<_$AppDatabase, $UserProgressTable, UserProgressData>
    ),
    UserProgressData,
    PrefetchHooks Function()>;
typedef $$SessionHistoryTableCreateCompanionBuilder = SessionHistoryCompanion
    Function({
  Value<int> id,
  required int studySetId,
  Value<DateTime> completedAt,
  required int correctAnswers,
  required int totalQuestions,
});
typedef $$SessionHistoryTableUpdateCompanionBuilder = SessionHistoryCompanion
    Function({
  Value<int> id,
  Value<int> studySetId,
  Value<DateTime> completedAt,
  Value<int> correctAnswers,
  Value<int> totalQuestions,
});

final class $$SessionHistoryTableReferences extends BaseReferences<
    _$AppDatabase, $SessionHistoryTable, SessionHistoryData> {
  $$SessionHistoryTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $StudySetsTable _studySetIdTable(_$AppDatabase db) =>
      db.studySets.createAlias(
          $_aliasNameGenerator(db.sessionHistory.studySetId, db.studySets.id));

  $$StudySetsTableProcessedTableManager get studySetId {
    final $_column = $_itemColumn<int>('study_set_id')!;

    final manager = $$StudySetsTableTableManager($_db, $_db.studySets)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_studySetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$SessionHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $SessionHistoryTable> {
  $$SessionHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get correctAnswers => $composableBuilder(
      column: $table.correctAnswers,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get totalQuestions => $composableBuilder(
      column: $table.totalQuestions,
      builder: (column) => ColumnFilters(column));

  $$StudySetsTableFilterComposer get studySetId {
    final $$StudySetsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.studySetId,
        referencedTable: $db.studySets,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StudySetsTableFilterComposer(
              $db: $db,
              $table: $db.studySets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SessionHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionHistoryTable> {
  $$SessionHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get correctAnswers => $composableBuilder(
      column: $table.correctAnswers,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get totalQuestions => $composableBuilder(
      column: $table.totalQuestions,
      builder: (column) => ColumnOrderings(column));

  $$StudySetsTableOrderingComposer get studySetId {
    final $$StudySetsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.studySetId,
        referencedTable: $db.studySets,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StudySetsTableOrderingComposer(
              $db: $db,
              $table: $db.studySets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SessionHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionHistoryTable> {
  $$SessionHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => column);

  GeneratedColumn<int> get correctAnswers => $composableBuilder(
      column: $table.correctAnswers, builder: (column) => column);

  GeneratedColumn<int> get totalQuestions => $composableBuilder(
      column: $table.totalQuestions, builder: (column) => column);

  $$StudySetsTableAnnotationComposer get studySetId {
    final $$StudySetsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.studySetId,
        referencedTable: $db.studySets,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StudySetsTableAnnotationComposer(
              $db: $db,
              $table: $db.studySets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SessionHistoryTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SessionHistoryTable,
    SessionHistoryData,
    $$SessionHistoryTableFilterComposer,
    $$SessionHistoryTableOrderingComposer,
    $$SessionHistoryTableAnnotationComposer,
    $$SessionHistoryTableCreateCompanionBuilder,
    $$SessionHistoryTableUpdateCompanionBuilder,
    (SessionHistoryData, $$SessionHistoryTableReferences),
    SessionHistoryData,
    PrefetchHooks Function({bool studySetId})> {
  $$SessionHistoryTableTableManager(
      _$AppDatabase db, $SessionHistoryTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> studySetId = const Value.absent(),
            Value<DateTime> completedAt = const Value.absent(),
            Value<int> correctAnswers = const Value.absent(),
            Value<int> totalQuestions = const Value.absent(),
          }) =>
              SessionHistoryCompanion(
            id: id,
            studySetId: studySetId,
            completedAt: completedAt,
            correctAnswers: correctAnswers,
            totalQuestions: totalQuestions,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int studySetId,
            Value<DateTime> completedAt = const Value.absent(),
            required int correctAnswers,
            required int totalQuestions,
          }) =>
              SessionHistoryCompanion.insert(
            id: id,
            studySetId: studySetId,
            completedAt: completedAt,
            correctAnswers: correctAnswers,
            totalQuestions: totalQuestions,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$SessionHistoryTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({studySetId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (studySetId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.studySetId,
                    referencedTable:
                        $$SessionHistoryTableReferences._studySetIdTable(db),
                    referencedColumn:
                        $$SessionHistoryTableReferences._studySetIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$SessionHistoryTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SessionHistoryTable,
    SessionHistoryData,
    $$SessionHistoryTableFilterComposer,
    $$SessionHistoryTableOrderingComposer,
    $$SessionHistoryTableAnnotationComposer,
    $$SessionHistoryTableCreateCompanionBuilder,
    $$SessionHistoryTableUpdateCompanionBuilder,
    (SessionHistoryData, $$SessionHistoryTableReferences),
    SessionHistoryData,
    PrefetchHooks Function({bool studySetId})>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$StudySetsTableTableManager get studySets =>
      $$StudySetsTableTableManager(_db, _db.studySets);
  $$StudyItemsTableTableManager get studyItems =>
      $$StudyItemsTableTableManager(_db, _db.studyItems);
  $$UserProgressTableTableManager get userProgress =>
      $$UserProgressTableTableManager(_db, _db.userProgress);
  $$SessionHistoryTableTableManager get sessionHistory =>
      $$SessionHistoryTableTableManager(_db, _db.sessionHistory);
}
