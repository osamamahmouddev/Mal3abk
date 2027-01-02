// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'internal_games_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$InternalGamesState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InternalGamesState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'InternalGamesState()';
}


}

/// @nodoc
class $InternalGamesStateCopyWith<$Res>  {
$InternalGamesStateCopyWith(InternalGamesState _, $Res Function(InternalGamesState) __);
}


/// Adds pattern-matching-related methods to [InternalGamesState].
extension InternalGamesStatePatterns on InternalGamesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( InternalGamesInitial value)?  initial,TResult Function( InternalGamesLoading value)?  loading,TResult Function( InternalGamesSuccess value)?  success,TResult Function( InternalGamesError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case InternalGamesInitial() when initial != null:
return initial(_that);case InternalGamesLoading() when loading != null:
return loading(_that);case InternalGamesSuccess() when success != null:
return success(_that);case InternalGamesError() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( InternalGamesInitial value)  initial,required TResult Function( InternalGamesLoading value)  loading,required TResult Function( InternalGamesSuccess value)  success,required TResult Function( InternalGamesError value)  error,}){
final _that = this;
switch (_that) {
case InternalGamesInitial():
return initial(_that);case InternalGamesLoading():
return loading(_that);case InternalGamesSuccess():
return success(_that);case InternalGamesError():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( InternalGamesInitial value)?  initial,TResult? Function( InternalGamesLoading value)?  loading,TResult? Function( InternalGamesSuccess value)?  success,TResult? Function( InternalGamesError value)?  error,}){
final _that = this;
switch (_that) {
case InternalGamesInitial() when initial != null:
return initial(_that);case InternalGamesLoading() when loading != null:
return loading(_that);case InternalGamesSuccess() when success != null:
return success(_that);case InternalGamesError() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( InternalGamePageModel data)?  success,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case InternalGamesInitial() when initial != null:
return initial();case InternalGamesLoading() when loading != null:
return loading();case InternalGamesSuccess() when success != null:
return success(_that.data);case InternalGamesError() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( InternalGamePageModel data)  success,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case InternalGamesInitial():
return initial();case InternalGamesLoading():
return loading();case InternalGamesSuccess():
return success(_that.data);case InternalGamesError():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( InternalGamePageModel data)?  success,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case InternalGamesInitial() when initial != null:
return initial();case InternalGamesLoading() when loading != null:
return loading();case InternalGamesSuccess() when success != null:
return success(_that.data);case InternalGamesError() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class InternalGamesInitial implements InternalGamesState {
  const InternalGamesInitial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InternalGamesInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'InternalGamesState.initial()';
}


}




/// @nodoc


class InternalGamesLoading implements InternalGamesState {
  const InternalGamesLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InternalGamesLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'InternalGamesState.loading()';
}


}




/// @nodoc


class InternalGamesSuccess implements InternalGamesState {
  const InternalGamesSuccess(this.data);
  

 final  InternalGamePageModel data;

/// Create a copy of InternalGamesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InternalGamesSuccessCopyWith<InternalGamesSuccess> get copyWith => _$InternalGamesSuccessCopyWithImpl<InternalGamesSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InternalGamesSuccess&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode => Object.hash(runtimeType,data);

@override
String toString() {
  return 'InternalGamesState.success(data: $data)';
}


}

/// @nodoc
abstract mixin class $InternalGamesSuccessCopyWith<$Res> implements $InternalGamesStateCopyWith<$Res> {
  factory $InternalGamesSuccessCopyWith(InternalGamesSuccess value, $Res Function(InternalGamesSuccess) _then) = _$InternalGamesSuccessCopyWithImpl;
@useResult
$Res call({
 InternalGamePageModel data
});




}
/// @nodoc
class _$InternalGamesSuccessCopyWithImpl<$Res>
    implements $InternalGamesSuccessCopyWith<$Res> {
  _$InternalGamesSuccessCopyWithImpl(this._self, this._then);

  final InternalGamesSuccess _self;
  final $Res Function(InternalGamesSuccess) _then;

/// Create a copy of InternalGamesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(InternalGamesSuccess(
null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as InternalGamePageModel,
  ));
}


}

/// @nodoc


class InternalGamesError implements InternalGamesState {
  const InternalGamesError(this.message);
  

 final  String message;

/// Create a copy of InternalGamesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InternalGamesErrorCopyWith<InternalGamesError> get copyWith => _$InternalGamesErrorCopyWithImpl<InternalGamesError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InternalGamesError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'InternalGamesState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class $InternalGamesErrorCopyWith<$Res> implements $InternalGamesStateCopyWith<$Res> {
  factory $InternalGamesErrorCopyWith(InternalGamesError value, $Res Function(InternalGamesError) _then) = _$InternalGamesErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$InternalGamesErrorCopyWithImpl<$Res>
    implements $InternalGamesErrorCopyWith<$Res> {
  _$InternalGamesErrorCopyWithImpl(this._self, this._then);

  final InternalGamesError _self;
  final $Res Function(InternalGamesError) _then;

/// Create a copy of InternalGamesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(InternalGamesError(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
