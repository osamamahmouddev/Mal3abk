// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'squad_promo_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SquadPromoState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SquadPromoState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SquadPromoState()';
}


}

/// @nodoc
class $SquadPromoStateCopyWith<$Res>  {
$SquadPromoStateCopyWith(SquadPromoState _, $Res Function(SquadPromoState) __);
}


/// Adds pattern-matching-related methods to [SquadPromoState].
extension SquadPromoStatePatterns on SquadPromoState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SquadPromoInitial value)?  initial,TResult Function( SquadPromoLoading value)?  loading,TResult Function( SquadPromoTeamsLoaded value)?  teamsLoaded,TResult Function( SquadPromoError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SquadPromoInitial() when initial != null:
return initial(_that);case SquadPromoLoading() when loading != null:
return loading(_that);case SquadPromoTeamsLoaded() when teamsLoaded != null:
return teamsLoaded(_that);case SquadPromoError() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SquadPromoInitial value)  initial,required TResult Function( SquadPromoLoading value)  loading,required TResult Function( SquadPromoTeamsLoaded value)  teamsLoaded,required TResult Function( SquadPromoError value)  error,}){
final _that = this;
switch (_that) {
case SquadPromoInitial():
return initial(_that);case SquadPromoLoading():
return loading(_that);case SquadPromoTeamsLoaded():
return teamsLoaded(_that);case SquadPromoError():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SquadPromoInitial value)?  initial,TResult? Function( SquadPromoLoading value)?  loading,TResult? Function( SquadPromoTeamsLoaded value)?  teamsLoaded,TResult? Function( SquadPromoError value)?  error,}){
final _that = this;
switch (_that) {
case SquadPromoInitial() when initial != null:
return initial(_that);case SquadPromoLoading() when loading != null:
return loading(_that);case SquadPromoTeamsLoaded() when teamsLoaded != null:
return teamsLoaded(_that);case SquadPromoError() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( List<TeamSummaryModel> teams,  String? selectedTeamId,  SquadPromoStatusModel? status,  SquadPromoInviteModel? invite,  bool isCreatingInvite,  String? message)?  teamsLoaded,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SquadPromoInitial() when initial != null:
return initial();case SquadPromoLoading() when loading != null:
return loading();case SquadPromoTeamsLoaded() when teamsLoaded != null:
return teamsLoaded(_that.teams,_that.selectedTeamId,_that.status,_that.invite,_that.isCreatingInvite,_that.message);case SquadPromoError() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( List<TeamSummaryModel> teams,  String? selectedTeamId,  SquadPromoStatusModel? status,  SquadPromoInviteModel? invite,  bool isCreatingInvite,  String? message)  teamsLoaded,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case SquadPromoInitial():
return initial();case SquadPromoLoading():
return loading();case SquadPromoTeamsLoaded():
return teamsLoaded(_that.teams,_that.selectedTeamId,_that.status,_that.invite,_that.isCreatingInvite,_that.message);case SquadPromoError():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( List<TeamSummaryModel> teams,  String? selectedTeamId,  SquadPromoStatusModel? status,  SquadPromoInviteModel? invite,  bool isCreatingInvite,  String? message)?  teamsLoaded,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case SquadPromoInitial() when initial != null:
return initial();case SquadPromoLoading() when loading != null:
return loading();case SquadPromoTeamsLoaded() when teamsLoaded != null:
return teamsLoaded(_that.teams,_that.selectedTeamId,_that.status,_that.invite,_that.isCreatingInvite,_that.message);case SquadPromoError() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class SquadPromoInitial implements SquadPromoState {
  const SquadPromoInitial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SquadPromoInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SquadPromoState.initial()';
}


}




/// @nodoc


class SquadPromoLoading implements SquadPromoState {
  const SquadPromoLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SquadPromoLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SquadPromoState.loading()';
}


}




/// @nodoc


class SquadPromoTeamsLoaded implements SquadPromoState {
  const SquadPromoTeamsLoaded({required final  List<TeamSummaryModel> teams, this.selectedTeamId, this.status, this.invite, this.isCreatingInvite = false, this.message}): _teams = teams;
  

 final  List<TeamSummaryModel> _teams;
 List<TeamSummaryModel> get teams {
  if (_teams is EqualUnmodifiableListView) return _teams;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_teams);
}

 final  String? selectedTeamId;
 final  SquadPromoStatusModel? status;
 final  SquadPromoInviteModel? invite;
@JsonKey() final  bool isCreatingInvite;
 final  String? message;

/// Create a copy of SquadPromoState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SquadPromoTeamsLoadedCopyWith<SquadPromoTeamsLoaded> get copyWith => _$SquadPromoTeamsLoadedCopyWithImpl<SquadPromoTeamsLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SquadPromoTeamsLoaded&&const DeepCollectionEquality().equals(other._teams, _teams)&&(identical(other.selectedTeamId, selectedTeamId) || other.selectedTeamId == selectedTeamId)&&(identical(other.status, status) || other.status == status)&&(identical(other.invite, invite) || other.invite == invite)&&(identical(other.isCreatingInvite, isCreatingInvite) || other.isCreatingInvite == isCreatingInvite)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_teams),selectedTeamId,status,invite,isCreatingInvite,message);

@override
String toString() {
  return 'SquadPromoState.teamsLoaded(teams: $teams, selectedTeamId: $selectedTeamId, status: $status, invite: $invite, isCreatingInvite: $isCreatingInvite, message: $message)';
}


}

/// @nodoc
abstract mixin class $SquadPromoTeamsLoadedCopyWith<$Res> implements $SquadPromoStateCopyWith<$Res> {
  factory $SquadPromoTeamsLoadedCopyWith(SquadPromoTeamsLoaded value, $Res Function(SquadPromoTeamsLoaded) _then) = _$SquadPromoTeamsLoadedCopyWithImpl;
@useResult
$Res call({
 List<TeamSummaryModel> teams, String? selectedTeamId, SquadPromoStatusModel? status, SquadPromoInviteModel? invite, bool isCreatingInvite, String? message
});




}
/// @nodoc
class _$SquadPromoTeamsLoadedCopyWithImpl<$Res>
    implements $SquadPromoTeamsLoadedCopyWith<$Res> {
  _$SquadPromoTeamsLoadedCopyWithImpl(this._self, this._then);

  final SquadPromoTeamsLoaded _self;
  final $Res Function(SquadPromoTeamsLoaded) _then;

/// Create a copy of SquadPromoState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? teams = null,Object? selectedTeamId = freezed,Object? status = freezed,Object? invite = freezed,Object? isCreatingInvite = null,Object? message = freezed,}) {
  return _then(SquadPromoTeamsLoaded(
teams: null == teams ? _self._teams : teams // ignore: cast_nullable_to_non_nullable
as List<TeamSummaryModel>,selectedTeamId: freezed == selectedTeamId ? _self.selectedTeamId : selectedTeamId // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SquadPromoStatusModel?,invite: freezed == invite ? _self.invite : invite // ignore: cast_nullable_to_non_nullable
as SquadPromoInviteModel?,isCreatingInvite: null == isCreatingInvite ? _self.isCreatingInvite : isCreatingInvite // ignore: cast_nullable_to_non_nullable
as bool,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class SquadPromoError implements SquadPromoState {
  const SquadPromoError(this.message);
  

 final  String message;

/// Create a copy of SquadPromoState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SquadPromoErrorCopyWith<SquadPromoError> get copyWith => _$SquadPromoErrorCopyWithImpl<SquadPromoError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SquadPromoError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'SquadPromoState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class $SquadPromoErrorCopyWith<$Res> implements $SquadPromoStateCopyWith<$Res> {
  factory $SquadPromoErrorCopyWith(SquadPromoError value, $Res Function(SquadPromoError) _then) = _$SquadPromoErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$SquadPromoErrorCopyWithImpl<$Res>
    implements $SquadPromoErrorCopyWith<$Res> {
  _$SquadPromoErrorCopyWithImpl(this._self, this._then);

  final SquadPromoError _self;
  final $Res Function(SquadPromoError) _then;

/// Create a copy of SquadPromoState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(SquadPromoError(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
