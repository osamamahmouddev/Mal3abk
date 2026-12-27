// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'internal_game_details_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$InternalGameDetailsState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InternalGameDetailsState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'InternalGameDetailsState()';
}


}

/// @nodoc
class $InternalGameDetailsStateCopyWith<$Res>  {
$InternalGameDetailsStateCopyWith(InternalGameDetailsState _, $Res Function(InternalGameDetailsState) __);
}


/// Adds pattern-matching-related methods to [InternalGameDetailsState].
extension InternalGameDetailsStatePatterns on InternalGameDetailsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( InternalGameDetailsInitial value)?  initial,TResult Function( InternalGameDetailsLoading value)?  loading,TResult Function( InternalGameDetailsSuccess value)?  success,TResult Function( InternalGameDetailsError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case InternalGameDetailsInitial() when initial != null:
return initial(_that);case InternalGameDetailsLoading() when loading != null:
return loading(_that);case InternalGameDetailsSuccess() when success != null:
return success(_that);case InternalGameDetailsError() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( InternalGameDetailsInitial value)  initial,required TResult Function( InternalGameDetailsLoading value)  loading,required TResult Function( InternalGameDetailsSuccess value)  success,required TResult Function( InternalGameDetailsError value)  error,}){
final _that = this;
switch (_that) {
case InternalGameDetailsInitial():
return initial(_that);case InternalGameDetailsLoading():
return loading(_that);case InternalGameDetailsSuccess():
return success(_that);case InternalGameDetailsError():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( InternalGameDetailsInitial value)?  initial,TResult? Function( InternalGameDetailsLoading value)?  loading,TResult? Function( InternalGameDetailsSuccess value)?  success,TResult? Function( InternalGameDetailsError value)?  error,}){
final _that = this;
switch (_that) {
case InternalGameDetailsInitial() when initial != null:
return initial(_that);case InternalGameDetailsLoading() when loading != null:
return loading(_that);case InternalGameDetailsSuccess() when success != null:
return success(_that);case InternalGameDetailsError() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( InternalGameModel game,  bool busy,  String? message)?  success,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case InternalGameDetailsInitial() when initial != null:
return initial();case InternalGameDetailsLoading() when loading != null:
return loading();case InternalGameDetailsSuccess() when success != null:
return success(_that.game,_that.busy,_that.message);case InternalGameDetailsError() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( InternalGameModel game,  bool busy,  String? message)  success,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case InternalGameDetailsInitial():
return initial();case InternalGameDetailsLoading():
return loading();case InternalGameDetailsSuccess():
return success(_that.game,_that.busy,_that.message);case InternalGameDetailsError():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( InternalGameModel game,  bool busy,  String? message)?  success,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case InternalGameDetailsInitial() when initial != null:
return initial();case InternalGameDetailsLoading() when loading != null:
return loading();case InternalGameDetailsSuccess() when success != null:
return success(_that.game,_that.busy,_that.message);case InternalGameDetailsError() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class InternalGameDetailsInitial implements InternalGameDetailsState {
  const InternalGameDetailsInitial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InternalGameDetailsInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'InternalGameDetailsState.initial()';
}


}




/// @nodoc


class InternalGameDetailsLoading implements InternalGameDetailsState {
  const InternalGameDetailsLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InternalGameDetailsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'InternalGameDetailsState.loading()';
}


}




/// @nodoc


class InternalGameDetailsSuccess implements InternalGameDetailsState {
  const InternalGameDetailsSuccess(this.game, {this.busy = false, this.message});
  

 final  InternalGameModel game;
@JsonKey() final  bool busy;
 final  String? message;

/// Create a copy of InternalGameDetailsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InternalGameDetailsSuccessCopyWith<InternalGameDetailsSuccess> get copyWith => _$InternalGameDetailsSuccessCopyWithImpl<InternalGameDetailsSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InternalGameDetailsSuccess&&(identical(other.game, game) || other.game == game)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,game,busy,message);

@override
String toString() {
  return 'InternalGameDetailsState.success(game: $game, busy: $busy, message: $message)';
}


}

/// @nodoc
abstract mixin class $InternalGameDetailsSuccessCopyWith<$Res> implements $InternalGameDetailsStateCopyWith<$Res> {
  factory $InternalGameDetailsSuccessCopyWith(InternalGameDetailsSuccess value, $Res Function(InternalGameDetailsSuccess) _then) = _$InternalGameDetailsSuccessCopyWithImpl;
@useResult
$Res call({
 InternalGameModel game, bool busy, String? message
});




}
/// @nodoc
class _$InternalGameDetailsSuccessCopyWithImpl<$Res>
    implements $InternalGameDetailsSuccessCopyWith<$Res> {
  _$InternalGameDetailsSuccessCopyWithImpl(this._self, this._then);

  final InternalGameDetailsSuccess _self;
  final $Res Function(InternalGameDetailsSuccess) _then;

/// Create a copy of InternalGameDetailsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? game = null,Object? busy = null,Object? message = freezed,}) {
  return _then(InternalGameDetailsSuccess(
null == game ? _self.game : game // ignore: cast_nullable_to_non_nullable
as InternalGameModel,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class InternalGameDetailsError implements InternalGameDetailsState {
  const InternalGameDetailsError(this.message);
  

 final  String message;

/// Create a copy of InternalGameDetailsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InternalGameDetailsErrorCopyWith<InternalGameDetailsError> get copyWith => _$InternalGameDetailsErrorCopyWithImpl<InternalGameDetailsError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InternalGameDetailsError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'InternalGameDetailsState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class $InternalGameDetailsErrorCopyWith<$Res> implements $InternalGameDetailsStateCopyWith<$Res> {
  factory $InternalGameDetailsErrorCopyWith(InternalGameDetailsError value, $Res Function(InternalGameDetailsError) _then) = _$InternalGameDetailsErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$InternalGameDetailsErrorCopyWithImpl<$Res>
    implements $InternalGameDetailsErrorCopyWith<$Res> {
  _$InternalGameDetailsErrorCopyWithImpl(this._self, this._then);

  final InternalGameDetailsError _self;
  final $Res Function(InternalGameDetailsError) _then;

/// Create a copy of InternalGameDetailsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(InternalGameDetailsError(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
