/// A sealed class representing the result of an operation.
///
/// Use [Result.success] for successful operations and [Result.failure] for errors.
///
/// Example:
/// ```dart
/// Result<StudySet> result = await repository.getById(id);
/// result.when(
///   success: (studySet) => print(studySet.title),
///   failure: (error) => print('Error: $error'),
/// );
/// ```
sealed class Result<T> {
  const Result();

  /// Creates a successful result with the given [data].
  const factory Result.success(T data) = Success<T>;

  /// Creates a failure result with the given [error] message.
  const factory Result.failure(String error) = Failure<T>;

  /// Returns true if this is a successful result.
  bool get isSuccess => this is Success<T>;

  /// Returns true if this is a failure result.
  bool get isFailure => this is Failure<T>;

  /// Returns the data if successful, otherwise throws.
  T get data {
    if (this is Success<T>) {
      return (this as Success<T>).value;
    }
    throw StateError('Cannot get data from a Failure result');
  }

  /// Returns the error message if failed, otherwise throws.
  String get error {
    if (this is Failure<T>) {
      return (this as Failure<T>).message;
    }
    throw StateError('Cannot get error from a Success result');
  }

  /// Returns the data if successful, otherwise returns null.
  T? get dataOrNull {
    if (this is Success<T>) {
      return (this as Success<T>).value;
    }
    return null;
  }

  /// Pattern match on the result.
  R when<R>({
    required R Function(T data) success,
    required R Function(String error) failure,
  }) {
    if (this is Success<T>) {
      return success((this as Success<T>).value);
    }
    return failure((this as Failure<T>).message);
  }

  /// Map the success value to a new type.
  Result<R> map<R>(R Function(T data) transform) {
    if (this is Success<T>) {
      return Result.success(transform((this as Success<T>).value));
    }
    return Result.failure((this as Failure<T>).message);
  }
}

/// Represents a successful result.
final class Success<T> extends Result<T> {
  const Success(this.value);

  /// The successful value.
  final T value;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Success<T> &&
          runtimeType == other.runtimeType &&
          value == other.value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'Success($value)';
}

/// Represents a failed result.
final class Failure<T> extends Result<T> {
  const Failure(this.message);

  /// The error message.
  final String message;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Failure<T> &&
          runtimeType == other.runtimeType &&
          message == other.message;

  @override
  int get hashCode => message.hashCode;

  @override
  String toString() => 'Failure($message)';
}
