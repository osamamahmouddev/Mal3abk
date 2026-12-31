// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'venue_recommendation_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$VenueRecommendationState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VenueRecommendationState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'VenueRecommendationState()';
}


}

/// @nodoc
class $VenueRecommendationStateCopyWith<$Res>  {
$VenueRecommendationStateCopyWith(VenueRecommendationState _, $Res Function(VenueRecommendationState) __);
}


/// Adds pattern-matching-related methods to [VenueRecommendationState].
extension VenueRecommendationStatePatterns on VenueRecommendationState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( VenueRecommendationInitial value)?  initial,TResult Function( VenueRecommendationSubmitting value)?  submitting,TResult Function( VenueRecommendationSuccess value)?  success,TResult Function( VenueRecommendationError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case VenueRecommendationInitial() when initial != null:
return initial(_that);case VenueRecommendationSubmitting() when submitting != null:
return submitting(_that);case VenueRecommendationSuccess() when success != null:
return success(_that);case VenueRecommendationError() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( VenueRecommendationInitial value)  initial,required TResult Function( VenueRecommendationSubmitting value)  submitting,required TResult Function( VenueRecommendationSuccess value)  success,required TResult Function( VenueRecommendationError value)  error,}){
final _that = this;
switch (_that) {
case VenueRecommendationInitial():
return initial(_that);case VenueRecommendationSubmitting():
return submitting(_that);case VenueRecommendationSuccess():
return success(_that);case VenueRecommendationError():
return error(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( VenueRecommendationInitial value)?  initial,TResult? Function( VenueRecommendationSubmitting value)?  submitting,TResult? Function( VenueRecommendationSuccess value)?  success,TResult? Function( VenueRecommendationError value)?  error,}){
final _that = this;
switch (_that) {
case VenueRecommendationInitial() when initial != null:
return initial(_that);case VenueRecommendationSubmitting() when submitting != null:
return submitting(_that);case VenueRecommendationSuccess() when success != null:
return success(_that);case VenueRecommendationError() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  submitting,TResult Function()?  success,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case VenueRecommendationInitial() when initial != null:
return initial();case VenueRecommendationSubmitting() when submitting != null:
return submitting();case VenueRecommendationSuccess() when success != null:
return success();case VenueRecommendationError() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  submitting,required TResult Function()  success,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case VenueRecommendationInitial():
return initial();case VenueRecommendationSubmitting():
return submitting();case VenueRecommendationSuccess():
return success();case VenueRecommendationError():
return error(_that.message);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  submitting,TResult? Function()?  success,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case VenueRecommendationInitial() when initial != null:
return initial();case VenueRecommendationSubmitting() when submitting != null:
return submitting();case VenueRecommendationSuccess() when success != null:
return success();case VenueRecommendationError() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class VenueRecommendationInitial extends VenueRecommendationState {
  const VenueRecommendationInitial(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VenueRecommendationInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'VenueRecommendationState.initial()';
}


}




/// @nodoc


class VenueRecommendationSubmitting extends VenueRecommendationState {
  const VenueRecommendationSubmitting(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VenueRecommendationSubmitting);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'VenueRecommendationState.submitting()';
}


}




/// @nodoc


class VenueRecommendationSuccess extends VenueRecommendationState {
  const VenueRecommendationSuccess(): super._();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VenueRecommendationSuccess);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'VenueRecommendationState.success()';
}


}




/// @nodoc


class VenueRecommendationError extends VenueRecommendationState {
  const VenueRecommendationError(this.message): super._();
  

 final  String message;

/// Create a copy of VenueRecommendationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VenueRecommendationErrorCopyWith<VenueRecommendationError> get copyWith => _$VenueRecommendationErrorCopyWithImpl<VenueRecommendationError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VenueRecommendationError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'VenueRecommendationState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class $VenueRecommendationErrorCopyWith<$Res> implements $VenueRecommendationStateCopyWith<$Res> {
  factory $VenueRecommendationErrorCopyWith(VenueRecommendationError value, $Res Function(VenueRecommendationError) _then) = _$VenueRecommendationErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$VenueRecommendationErrorCopyWithImpl<$Res>
    implements $VenueRecommendationErrorCopyWith<$Res> {
  _$VenueRecommendationErrorCopyWithImpl(this._self, this._then);

  final VenueRecommendationError _self;
  final $Res Function(VenueRecommendationError) _then;

/// Create a copy of VenueRecommendationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(VenueRecommendationError(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
