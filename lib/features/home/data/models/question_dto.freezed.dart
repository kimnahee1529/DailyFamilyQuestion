// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'question_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$QuestionDto {
  @JsonKey(name: 'questionId')
  String get id => throw _privateConstructorUsedError;
  String get content => throw _privateConstructorUsedError;
  DateTime get date => throw _privateConstructorUsedError;
  @JsonKey(name: 'hasAnswered')
  bool get isAnswered => throw _privateConstructorUsedError;
  @JsonKey(name: 'answerCount')
  int get totalAnswers => throw _privateConstructorUsedError;
  @JsonKey(name: 'memberCount')
  int get requiredAnswers => throw _privateConstructorUsedError;
  bool get isUnlocked => throw _privateConstructorUsedError;

  /// Create a copy of QuestionDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $QuestionDtoCopyWith<QuestionDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $QuestionDtoCopyWith<$Res> {
  factory $QuestionDtoCopyWith(
    QuestionDto value,
    $Res Function(QuestionDto) then,
  ) = _$QuestionDtoCopyWithImpl<$Res, QuestionDto>;
  @useResult
  $Res call({
    @JsonKey(name: 'questionId') String id,
    String content,
    DateTime date,
    @JsonKey(name: 'hasAnswered') bool isAnswered,
    @JsonKey(name: 'answerCount') int totalAnswers,
    @JsonKey(name: 'memberCount') int requiredAnswers,
    bool isUnlocked,
  });
}

/// @nodoc
class _$QuestionDtoCopyWithImpl<$Res, $Val extends QuestionDto>
    implements $QuestionDtoCopyWith<$Res> {
  _$QuestionDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of QuestionDto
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
abstract class _$$QuestionDtoImplCopyWith<$Res>
    implements $QuestionDtoCopyWith<$Res> {
  factory _$$QuestionDtoImplCopyWith(
    _$QuestionDtoImpl value,
    $Res Function(_$QuestionDtoImpl) then,
  ) = __$$QuestionDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    @JsonKey(name: 'questionId') String id,
    String content,
    DateTime date,
    @JsonKey(name: 'hasAnswered') bool isAnswered,
    @JsonKey(name: 'answerCount') int totalAnswers,
    @JsonKey(name: 'memberCount') int requiredAnswers,
    bool isUnlocked,
  });
}

/// @nodoc
class __$$QuestionDtoImplCopyWithImpl<$Res>
    extends _$QuestionDtoCopyWithImpl<$Res, _$QuestionDtoImpl>
    implements _$$QuestionDtoImplCopyWith<$Res> {
  __$$QuestionDtoImplCopyWithImpl(
    _$QuestionDtoImpl _value,
    $Res Function(_$QuestionDtoImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of QuestionDto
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
      _$QuestionDtoImpl(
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

class _$QuestionDtoImpl extends _QuestionDto {
  const _$QuestionDtoImpl({
    @JsonKey(name: 'questionId') required this.id,
    required this.content,
    required this.date,
    @JsonKey(name: 'hasAnswered') this.isAnswered = false,
    @JsonKey(name: 'answerCount') this.totalAnswers = 0,
    @JsonKey(name: 'memberCount') this.requiredAnswers = 1,
    this.isUnlocked = false,
  }) : super._();

  @override
  @JsonKey(name: 'questionId')
  final String id;
  @override
  final String content;
  @override
  final DateTime date;
  @override
  @JsonKey(name: 'hasAnswered')
  final bool isAnswered;
  @override
  @JsonKey(name: 'answerCount')
  final int totalAnswers;
  @override
  @JsonKey(name: 'memberCount')
  final int requiredAnswers;
  @override
  @JsonKey()
  final bool isUnlocked;

  @override
  String toString() {
    return 'QuestionDto(id: $id, content: $content, date: $date, isAnswered: $isAnswered, totalAnswers: $totalAnswers, requiredAnswers: $requiredAnswers, isUnlocked: $isUnlocked)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$QuestionDtoImpl &&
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

  /// Create a copy of QuestionDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$QuestionDtoImplCopyWith<_$QuestionDtoImpl> get copyWith =>
      __$$QuestionDtoImplCopyWithImpl<_$QuestionDtoImpl>(this, _$identity);
}

abstract class _QuestionDto extends QuestionDto {
  const factory _QuestionDto({
    @JsonKey(name: 'questionId') required final String id,
    required final String content,
    required final DateTime date,
    @JsonKey(name: 'hasAnswered') final bool isAnswered,
    @JsonKey(name: 'answerCount') final int totalAnswers,
    @JsonKey(name: 'memberCount') final int requiredAnswers,
    final bool isUnlocked,
  }) = _$QuestionDtoImpl;
  const _QuestionDto._() : super._();

  @override
  @JsonKey(name: 'questionId')
  String get id;
  @override
  String get content;
  @override
  DateTime get date;
  @override
  @JsonKey(name: 'hasAnswered')
  bool get isAnswered;
  @override
  @JsonKey(name: 'answerCount')
  int get totalAnswers;
  @override
  @JsonKey(name: 'memberCount')
  int get requiredAnswers;
  @override
  bool get isUnlocked;

  /// Create a copy of QuestionDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$QuestionDtoImplCopyWith<_$QuestionDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
