// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'internal_game_form_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$InternalGameFormState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InternalGameFormState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'InternalGameFormState()';
}


}

/// @nodoc
class $InternalGameFormStateCopyWith<$Res>  {
$InternalGameFormStateCopyWith(InternalGameFormState _, $Res Function(InternalGameFormState) __);
}


/// Adds pattern-matching-related methods to [InternalGameFormState].
extension InternalGameFormStatePatterns on InternalGameFormState {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( InternalGameFormInitial value)?  initial,TResult Function( InternalGameFormLoading value)?  loading,TResult Function( InternalGameFormSuccess value)?  success,TResult Function( InternalGameFormError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case InternalGameFormInitial() when initial != null:
return initial(_that);case InternalGameFormLoading() when loading != null:
return loading(_that);case InternalGameFormSuccess() when success != null:
return success(_that);case InternalGameFormError() when error != null:
return error(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( InternalGameFormInitial value)  initial,required TResult Function( InternalGameFormLoading value)  loading,required TResult Function( InternalGameFormSuccess value)  success,required TResult Function( InternalGameFormError value)  error,}){
final _that = this;
switch (_that) {
case InternalGameFormInitial():
return initial(_that);case InternalGameFormLoading():
return loading(_that);case InternalGameFormSuccess():
return success(_that);case InternalGameFormError():
return error(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( InternalGameFormInitial value)?  initial,TResult? Function( InternalGameFormLoading value)?  loading,TResult? Function( InternalGameFormSuccess value)?  success,TResult? Function( InternalGameFormError value)?  error,}){
final _that = this;
switch (_that) {
case InternalGameFormInitial() when initial != null:
return initial(_that);case InternalGameFormLoading() when loading != null:
return loading(_that);case InternalGameFormSuccess() when success != null:
return success(_that);case InternalGameFormError() when error != null:
return error(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( InternalGameModel game)?  success,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case InternalGameFormInitial() when initial != null:
return initial();case InternalGameFormLoading() when loading != null:
return loading();case InternalGameFormSuccess() when success != null:
return success(_that.game);case InternalGameFormError() when error != null:
return error(_that.message);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( InternalGameModel game)  success,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case InternalGameFormInitial():
return initial();case InternalGameFormLoading():
return loading();case InternalGameFormSuccess():
return success(_that.game);case InternalGameFormError():
return error(_that.message);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( InternalGameModel game)?  success,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case InternalGameFormInitial() when initial != null:
return initial();case InternalGameFormLoading() when loading != null:
return loading();case InternalGameFormSuccess() when success != null:
return success(_that.game);case InternalGameFormError() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class InternalGameFormInitial implements InternalGameFormState {
  const InternalGameFormInitial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InternalGameFormInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'InternalGameFormState.initial()';
}


}




/// @nodoc


class InternalGameFormLoading implements InternalGameFormState {
  const InternalGameFormLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InternalGameFormLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'InternalGameFormState.loading()';
}


}




/// @nodoc


class InternalGameFormSuccess implements InternalGameFormState {
  const InternalGameFormSuccess(this.game);
  

 final  InternalGameModel game;

/// Create a copy of InternalGameFormState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InternalGameFormSuccessCopyWith<InternalGameFormSuccess> get copyWith => _$InternalGameFormSuccessCopyWithImpl<InternalGameFormSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InternalGameFormSuccess&&(identical(other.game, game) || other.game == game));
}


@override
int get hashCode => Object.hash(runtimeType,game);

@override
String toString() {
  return 'InternalGameFormState.success(game: $game)';
}


}

/// @nodoc
abstract mixin class $InternalGameFormSuccessCopyWith<$Res> implements $InternalGameFormStateCopyWith<$Res> {
  factory $InternalGameFormSuccessCopyWith(InternalGameFormSuccess value, $Res Function(InternalGameFormSuccess) _then) = _$InternalGameFormSuccessCopyWithImpl;
@useResult
$Res call({
 InternalGameModel game
});




}
/// @nodoc
class _$InternalGameFormSuccessCopyWithImpl<$Res>
    implements $InternalGameFormSuccessCopyWith<$Res> {
  _$InternalGameFormSuccessCopyWithImpl(this._self, this._then);

  final InternalGameFormSuccess _self;
  final $Res Function(InternalGameFormSuccess) _then;

/// Create a copy of InternalGameFormState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? game = null,}) {
  return _then(InternalGameFormSuccess(
null == game ? _self.game : game // ignore: cast_nullable_to_non_nullable
as InternalGameModel,
  ));
}


}

/// @nodoc


class InternalGameFormError implements InternalGameFormState {
  const InternalGameFormError(this.message);
  

 final  String message;

/// Create a copy of InternalGameFormState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InternalGameFormErrorCopyWith<InternalGameFormError> get copyWith => _$InternalGameFormErrorCopyWithImpl<InternalGameFormError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InternalGameFormError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'InternalGameFormState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class $InternalGameFormErrorCopyWith<$Res> implements $InternalGameFormStateCopyWith<$Res> {
  factory $InternalGameFormErrorCopyWith(InternalGameFormError value, $Res Function(InternalGameFormError) _then) = _$InternalGameFormErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$InternalGameFormErrorCopyWithImpl<$Res>
    implements $InternalGameFormErrorCopyWith<$Res> {
  _$InternalGameFormErrorCopyWithImpl(this._self, this._then);

  final InternalGameFormError _self;
  final $Res Function(InternalGameFormError) _then;

/// Create a copy of InternalGameFormState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(InternalGameFormError(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
