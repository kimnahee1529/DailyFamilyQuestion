// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'question.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$Question {
  String get id => throw _privateConstructorUsedError;
  String get content => throw _privateConstructorUsedError;
  DateTime get date => throw _privateConstructorUsedError;
  bool get isAnswered => throw _privateConstructorUsedError; // 내가 답변했는지
  int get totalAnswers => throw _privateConstructorUsedError; // 현재 답변 수
  int get requiredAnswers =>
      throw _privateConstructorUsedError; // 필요한 답변 수 (가족 구성원 수)
  bool get isUnlocked => throw _privateConstructorUsedError;

  /// Create a copy of Question
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $QuestionCopyWith<Question> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $QuestionCopyWith<$Res> {
  factory $QuestionCopyWith(Question value, $Res Function(Question) then) =
      _$QuestionCopyWithImpl<$Res, Question>;
  @useResult
  $Res call({
    String id,
    String content,
    DateTime date,
    bool isAnswered,
    int totalAnswers,
    int requiredAnswers,
    bool isUnlocked,
  });
}

/// @nodoc
class _$QuestionCopyWithImpl<$Res, $Val extends Question>
    implements $QuestionCopyWith<$Res> {
  _$QuestionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Question
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? content = null,
    Object? date = null,
    Object? isAnswered = null,
    Object? totalAnswers = null,
    Object? requiredAnswers = null,
    Object? isUnlocked = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            content: null == content
                ? _value.content
                : content // ignore: cast_nullable_to_non_nullable
                      as String,
            date: null == date
                ? _value.date
                : date // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            isAnswered: null == isAnswered
                ? _value.isAnswered
                : isAnswered // ignore: cast_nullable_to_non_nullable
                      as bool,
            totalAnswers: null == totalAnswers
                ? _value.totalAnswers
                : totalAnswers // ignore: cast_nullable_to_non_nullable
                      as int,
            requiredAnswers: null == requiredAnswers
                ? _value.requiredAnswers
                : requiredAnswers // ignore: cast_nullable_to_non_nullable
                      as int,
            isUnlocked: null == isUnlocked
                ? _value.isUnlocked
                : isUnlocked // ignore: cast_nullable_to_non_nullable
                      as bool,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$QuestionImplCopyWith<$Res>
    implements $QuestionCopyWith<$Res> {
  factory _$$QuestionImplCopyWith(
    _$QuestionImpl value,
    $Res Function(_$QuestionImpl) then,
  ) = __$$QuestionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String content,
    DateTime date,
    bool isAnswered,
    int totalAnswers,
    int requiredAnswers,
    bool isUnlocked,
  });
}

/// @nodoc
class __$$QuestionImplCopyWithImpl<$Res>
    extends _$QuestionCopyWithImpl<$Res, _$QuestionImpl>
    implements _$$QuestionImplCopyWith<$Res> {
  __$$QuestionImplCopyWithImpl(
    _$QuestionImpl _value,
    $Res Function(_$QuestionImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Question
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? content = null,
    Object? date = null,
    Object? isAnswered = null,
    Object? totalAnswers = null,
    Object? requiredAnswers = null,
    Object? isUnlocked = null,
  }) {
    return _then(
      _$QuestionImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        content: null == content
            ? _value.content
            : content // ignore: cast_nullable_to_non_nullable
                  as String,
        date: null == date
            ? _value.date
            : date // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        isAnswered: null == isAnswered
            ? _value.isAnswered
            : isAnswered // ignore: cast_nullable_to_non_nullable
                  as bool,
        totalAnswers: null == totalAnswers
            ? _value.totalAnswers
            : totalAnswers // ignore: cast_nullable_to_non_nullable
                  as int,
        requiredAnswers: null == requiredAnswers
            ? _value.requiredAnswers
            : requiredAnswers // ignore: cast_nullable_to_non_nullable
                  as int,
        isUnlocked: null == isUnlocked
            ? _value.isUnlocked
            : isUnlocked // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// @nodoc

class _$QuestionImpl extends _Question {
  const _$QuestionImpl({
    required this.id,
    required this.content,
    required this.date,
    required this.isAnswered,
    required this.totalAnswers,
    required this.requiredAnswers,
    this.isUnlocked = false,
  }) : super._();

  @override
  final String id;
  @override
  final String content;
  @override
  final DateTime date;
  @override
  final bool isAnswered;
  // 내가 답변했는지
  @override
  final int totalAnswers;
  // 현재 답변 수
  @override
  final int requiredAnswers;
  // 필요한 답변 수 (가족 구성원 수)
  @override
  @JsonKey()
  final bool isUnlocked;

  @override
  String toString() {
    return 'Question(id: $id, content: $content, date: $date, isAnswered: $isAnswered, totalAnswers: $totalAnswers, requiredAnswers: $requiredAnswers, isUnlocked: $isUnlocked)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$QuestionImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.content, content) || other.content == content) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.isAnswered, isAnswered) ||
                other.isAnswered == isAnswered) &&
            (identical(other.totalAnswers, totalAnswers) ||
                other.totalAnswers == totalAnswers) &&
            (identical(other.requiredAnswers, requiredAnswers) ||
                other.requiredAnswers == requiredAnswers) &&
            (identical(other.isUnlocked, isUnlocked) ||
                other.isUnlocked == isUnlocked));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    content,
    date,
    isAnswered,
    totalAnswers,
    requiredAnswers,
    isUnlocked,
  );

  /// Create a copy of Question
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$QuestionImplCopyWith<_$QuestionImpl> get copyWith =>
      __$$QuestionImplCopyWithImpl<_$QuestionImpl>(this, _$identity);
}

abstract class _Question extends Question {
  const factory _Question({
    required final String id,
    required final String content,
    required final DateTime date,
    required final bool isAnswered,
    required final int totalAnswers,
    required final int requiredAnswers,
    final bool isUnlocked,
  }) = _$QuestionImpl;
  const _Question._() : super._();

  @override
  String get id;
  @override
  String get content;
  @override
  DateTime get date;
  @override
  bool get isAnswered; // 내가 답변했는지
  @override
  int get totalAnswers; // 현재 답변 수
  @override
  int get requiredAnswers; // 필요한 답변 수 (가족 구성원 수)
  @override
  bool get isUnlocked;

  /// Create a copy of Question
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$QuestionImplCopyWith<_$QuestionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
