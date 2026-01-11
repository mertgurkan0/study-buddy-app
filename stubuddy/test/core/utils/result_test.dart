import 'package:flutter_test/flutter_test.dart';
import 'package:stubuddy/core/utils/result.dart';

void main() {
  group('Result', () {
    group('Success', () {
      test('isSuccess returns true', () {
        const result = Result<int>.success(42);
        expect(result.isSuccess, isTrue);
        expect(result.isFailure, isFalse);
      });

      test('data returns the value', () {
        const result = Result<String>.success('hello');
        expect(result.data, equals('hello'));
      });

      test('dataOrNull returns the value', () {
        const result = Result<int>.success(42);
        expect(result.dataOrNull, equals(42));
      });

      test('error throws StateError', () {
        const result = Result<int>.success(42);
        expect(() => result.error, throwsStateError);
      });

      test('when calls success callback', () {
        const result = Result<int>.success(42);
        final value = result.when(
          success: (data) => data * 2,
          failure: (error) => -1,
        );
        expect(value, equals(84));
      });

      test('map transforms the value', () {
        const result = Result<int>.success(42);
        final mapped = result.map((data) => data.toString());
        expect(mapped.isSuccess, isTrue);
        expect(mapped.data, equals('42'));
      });

      test('equality works correctly', () {
        const result1 = Result<int>.success(42);
        const result2 = Result<int>.success(42);
        const result3 = Result<int>.success(43);
        expect(result1, equals(result2));
        expect(result1, isNot(equals(result3)));
      });

      test('toString returns readable format', () {
        const result = Result<int>.success(42);
        expect(result.toString(), equals('Success(42)'));
      });
    });

    group('Failure', () {
      test('isFailure returns true', () {
        const result = Result<int>.failure('error');
        expect(result.isFailure, isTrue);
        expect(result.isSuccess, isFalse);
      });

      test('error returns the message', () {
        const result = Result<String>.failure('something went wrong');
        expect(result.error, equals('something went wrong'));
      });

      test('dataOrNull returns null', () {
        const result = Result<int>.failure('error');
        expect(result.dataOrNull, isNull);
      });

      test('data throws StateError', () {
        const result = Result<int>.failure('error');
        expect(() => result.data, throwsStateError);
      });

      test('when calls failure callback', () {
        const result = Result<int>.failure('error');
        final value = result.when(
          success: (data) => data * 2,
          failure: (error) => -1,
        );
        expect(value, equals(-1));
      });

      test('map preserves the error', () {
        const result = Result<int>.failure('error');
        final mapped = result.map((data) => data.toString());
        expect(mapped.isFailure, isTrue);
        expect(mapped.error, equals('error'));
      });

      test('equality works correctly', () {
        const result1 = Result<int>.failure('error');
        const result2 = Result<int>.failure('error');
        const result3 = Result<int>.failure('other');
        expect(result1, equals(result2));
        expect(result1, isNot(equals(result3)));
      });

      test('toString returns readable format', () {
        const result = Result<int>.failure('error');
        expect(result.toString(), equals('Failure(error)'));
      });
    });
  });
}
