// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recommendations_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RecommendationFilterState {

 String get name; String? get category; bool? get isBio; int? get recommendedQuantityMin; int? get recommendedQuantityMax;
/// Create a copy of RecommendationFilterState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecommendationFilterStateCopyWith<RecommendationFilterState> get copyWith => _$RecommendationFilterStateCopyWithImpl<RecommendationFilterState>(this as RecommendationFilterState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecommendationFilterState&&(identical(other.name, name) || other.name == name)&&(identical(other.category, category) || other.category == category)&&(identical(other.isBio, isBio) || other.isBio == isBio)&&(identical(other.recommendedQuantityMin, recommendedQuantityMin) || other.recommendedQuantityMin == recommendedQuantityMin)&&(identical(other.recommendedQuantityMax, recommendedQuantityMax) || other.recommendedQuantityMax == recommendedQuantityMax));
}


@override
int get hashCode => Object.hash(runtimeType,name,category,isBio,recommendedQuantityMin,recommendedQuantityMax);

@override
String toString() {
  return 'RecommendationFilterState(name: $name, category: $category, isBio: $isBio, recommendedQuantityMin: $recommendedQuantityMin, recommendedQuantityMax: $recommendedQuantityMax)';
}


}

/// @nodoc
abstract mixin class $RecommendationFilterStateCopyWith<$Res>  {
  factory $RecommendationFilterStateCopyWith(RecommendationFilterState value, $Res Function(RecommendationFilterState) _then) = _$RecommendationFilterStateCopyWithImpl;
@useResult
$Res call({
 String name, String? category, bool? isBio, int? recommendedQuantityMin, int? recommendedQuantityMax
});




}
/// @nodoc
class _$RecommendationFilterStateCopyWithImpl<$Res>
    implements $RecommendationFilterStateCopyWith<$Res> {
  _$RecommendationFilterStateCopyWithImpl(this._self, this._then);

  final RecommendationFilterState _self;
  final $Res Function(RecommendationFilterState) _then;

/// Create a copy of RecommendationFilterState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? category = freezed,Object? isBio = freezed,Object? recommendedQuantityMin = freezed,Object? recommendedQuantityMax = freezed,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,isBio: freezed == isBio ? _self.isBio : isBio // ignore: cast_nullable_to_non_nullable
as bool?,recommendedQuantityMin: freezed == recommendedQuantityMin ? _self.recommendedQuantityMin : recommendedQuantityMin // ignore: cast_nullable_to_non_nullable
as int?,recommendedQuantityMax: freezed == recommendedQuantityMax ? _self.recommendedQuantityMax : recommendedQuantityMax // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [RecommendationFilterState].
extension RecommendationFilterStatePatterns on RecommendationFilterState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecommendationFilterState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecommendationFilterState() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecommendationFilterState value)  $default,){
final _that = this;
switch (_that) {
case _RecommendationFilterState():
return $default(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecommendationFilterState value)?  $default,){
final _that = this;
switch (_that) {
case _RecommendationFilterState() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String? category,  bool? isBio,  int? recommendedQuantityMin,  int? recommendedQuantityMax)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecommendationFilterState() when $default != null:
return $default(_that.name,_that.category,_that.isBio,_that.recommendedQuantityMin,_that.recommendedQuantityMax);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String? category,  bool? isBio,  int? recommendedQuantityMin,  int? recommendedQuantityMax)  $default,) {final _that = this;
switch (_that) {
case _RecommendationFilterState():
return $default(_that.name,_that.category,_that.isBio,_that.recommendedQuantityMin,_that.recommendedQuantityMax);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String? category,  bool? isBio,  int? recommendedQuantityMin,  int? recommendedQuantityMax)?  $default,) {final _that = this;
switch (_that) {
case _RecommendationFilterState() when $default != null:
return $default(_that.name,_that.category,_that.isBio,_that.recommendedQuantityMin,_that.recommendedQuantityMax);case _:
  return null;

}
}

}

/// @nodoc


class _RecommendationFilterState implements RecommendationFilterState {
  const _RecommendationFilterState({this.name = '', this.category, this.isBio, this.recommendedQuantityMin, this.recommendedQuantityMax});
  

@override@JsonKey() final  String name;
@override final  String? category;
@override final  bool? isBio;
@override final  int? recommendedQuantityMin;
@override final  int? recommendedQuantityMax;

/// Create a copy of RecommendationFilterState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecommendationFilterStateCopyWith<_RecommendationFilterState> get copyWith => __$RecommendationFilterStateCopyWithImpl<_RecommendationFilterState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecommendationFilterState&&(identical(other.name, name) || other.name == name)&&(identical(other.category, category) || other.category == category)&&(identical(other.isBio, isBio) || other.isBio == isBio)&&(identical(other.recommendedQuantityMin, recommendedQuantityMin) || other.recommendedQuantityMin == recommendedQuantityMin)&&(identical(other.recommendedQuantityMax, recommendedQuantityMax) || other.recommendedQuantityMax == recommendedQuantityMax));
}


@override
int get hashCode => Object.hash(runtimeType,name,category,isBio,recommendedQuantityMin,recommendedQuantityMax);

@override
String toString() {
  return 'RecommendationFilterState(name: $name, category: $category, isBio: $isBio, recommendedQuantityMin: $recommendedQuantityMin, recommendedQuantityMax: $recommendedQuantityMax)';
}


}

/// @nodoc
abstract mixin class _$RecommendationFilterStateCopyWith<$Res> implements $RecommendationFilterStateCopyWith<$Res> {
  factory _$RecommendationFilterStateCopyWith(_RecommendationFilterState value, $Res Function(_RecommendationFilterState) _then) = __$RecommendationFilterStateCopyWithImpl;
@override @useResult
$Res call({
 String name, String? category, bool? isBio, int? recommendedQuantityMin, int? recommendedQuantityMax
});




}
/// @nodoc
class __$RecommendationFilterStateCopyWithImpl<$Res>
    implements _$RecommendationFilterStateCopyWith<$Res> {
  __$RecommendationFilterStateCopyWithImpl(this._self, this._then);

  final _RecommendationFilterState _self;
  final $Res Function(_RecommendationFilterState) _then;

/// Create a copy of RecommendationFilterState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? category = freezed,Object? isBio = freezed,Object? recommendedQuantityMin = freezed,Object? recommendedQuantityMax = freezed,}) {
  return _then(_RecommendationFilterState(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,isBio: freezed == isBio ? _self.isBio : isBio // ignore: cast_nullable_to_non_nullable
as bool?,recommendedQuantityMin: freezed == recommendedQuantityMin ? _self.recommendedQuantityMin : recommendedQuantityMin // ignore: cast_nullable_to_non_nullable
as int?,recommendedQuantityMax: freezed == recommendedQuantityMax ? _self.recommendedQuantityMax : recommendedQuantityMax // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc
mixin _$RecommendationListState {

 List<RecommendationRow> get items; String? get nextPageToken; bool get isRefreshing; bool get isLoadingMore; Object? get loadMoreError;
/// Create a copy of RecommendationListState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecommendationListStateCopyWith<RecommendationListState> get copyWith => _$RecommendationListStateCopyWithImpl<RecommendationListState>(this as RecommendationListState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecommendationListState&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.nextPageToken, nextPageToken) || other.nextPageToken == nextPageToken)&&(identical(other.isRefreshing, isRefreshing) || other.isRefreshing == isRefreshing)&&(identical(other.isLoadingMore, isLoadingMore) || other.isLoadingMore == isLoadingMore)&&const DeepCollectionEquality().equals(other.loadMoreError, loadMoreError));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items),nextPageToken,isRefreshing,isLoadingMore,const DeepCollectionEquality().hash(loadMoreError));

@override
String toString() {
  return 'RecommendationListState(items: $items, nextPageToken: $nextPageToken, isRefreshing: $isRefreshing, isLoadingMore: $isLoadingMore, loadMoreError: $loadMoreError)';
}


}

/// @nodoc
abstract mixin class $RecommendationListStateCopyWith<$Res>  {
  factory $RecommendationListStateCopyWith(RecommendationListState value, $Res Function(RecommendationListState) _then) = _$RecommendationListStateCopyWithImpl;
@useResult
$Res call({
 List<RecommendationRow> items, String? nextPageToken, bool isRefreshing, bool isLoadingMore, Object? loadMoreError
});




}
/// @nodoc
class _$RecommendationListStateCopyWithImpl<$Res>
    implements $RecommendationListStateCopyWith<$Res> {
  _$RecommendationListStateCopyWithImpl(this._self, this._then);

  final RecommendationListState _self;
  final $Res Function(RecommendationListState) _then;

/// Create a copy of RecommendationListState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? nextPageToken = freezed,Object? isRefreshing = null,Object? isLoadingMore = null,Object? loadMoreError = freezed,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<RecommendationRow>,nextPageToken: freezed == nextPageToken ? _self.nextPageToken : nextPageToken // ignore: cast_nullable_to_non_nullable
as String?,isRefreshing: null == isRefreshing ? _self.isRefreshing : isRefreshing // ignore: cast_nullable_to_non_nullable
as bool,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,loadMoreError: freezed == loadMoreError ? _self.loadMoreError : loadMoreError ,
  ));
}

}


/// Adds pattern-matching-related methods to [RecommendationListState].
extension RecommendationListStatePatterns on RecommendationListState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecommendationListState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecommendationListState() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecommendationListState value)  $default,){
final _that = this;
switch (_that) {
case _RecommendationListState():
return $default(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecommendationListState value)?  $default,){
final _that = this;
switch (_that) {
case _RecommendationListState() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<RecommendationRow> items,  String? nextPageToken,  bool isRefreshing,  bool isLoadingMore,  Object? loadMoreError)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecommendationListState() when $default != null:
return $default(_that.items,_that.nextPageToken,_that.isRefreshing,_that.isLoadingMore,_that.loadMoreError);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<RecommendationRow> items,  String? nextPageToken,  bool isRefreshing,  bool isLoadingMore,  Object? loadMoreError)  $default,) {final _that = this;
switch (_that) {
case _RecommendationListState():
return $default(_that.items,_that.nextPageToken,_that.isRefreshing,_that.isLoadingMore,_that.loadMoreError);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<RecommendationRow> items,  String? nextPageToken,  bool isRefreshing,  bool isLoadingMore,  Object? loadMoreError)?  $default,) {final _that = this;
switch (_that) {
case _RecommendationListState() when $default != null:
return $default(_that.items,_that.nextPageToken,_that.isRefreshing,_that.isLoadingMore,_that.loadMoreError);case _:
  return null;

}
}

}

/// @nodoc


class _RecommendationListState implements RecommendationListState {
  const _RecommendationListState({final  List<RecommendationRow> items = const <RecommendationRow>[], this.nextPageToken, this.isRefreshing = false, this.isLoadingMore = false, this.loadMoreError}): _items = items;
  

 final  List<RecommendationRow> _items;
@override@JsonKey() List<RecommendationRow> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  String? nextPageToken;
@override@JsonKey() final  bool isRefreshing;
@override@JsonKey() final  bool isLoadingMore;
@override final  Object? loadMoreError;

/// Create a copy of RecommendationListState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecommendationListStateCopyWith<_RecommendationListState> get copyWith => __$RecommendationListStateCopyWithImpl<_RecommendationListState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecommendationListState&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.nextPageToken, nextPageToken) || other.nextPageToken == nextPageToken)&&(identical(other.isRefreshing, isRefreshing) || other.isRefreshing == isRefreshing)&&(identical(other.isLoadingMore, isLoadingMore) || other.isLoadingMore == isLoadingMore)&&const DeepCollectionEquality().equals(other.loadMoreError, loadMoreError));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),nextPageToken,isRefreshing,isLoadingMore,const DeepCollectionEquality().hash(loadMoreError));

@override
String toString() {
  return 'RecommendationListState(items: $items, nextPageToken: $nextPageToken, isRefreshing: $isRefreshing, isLoadingMore: $isLoadingMore, loadMoreError: $loadMoreError)';
}


}

/// @nodoc
abstract mixin class _$RecommendationListStateCopyWith<$Res> implements $RecommendationListStateCopyWith<$Res> {
  factory _$RecommendationListStateCopyWith(_RecommendationListState value, $Res Function(_RecommendationListState) _then) = __$RecommendationListStateCopyWithImpl;
@override @useResult
$Res call({
 List<RecommendationRow> items, String? nextPageToken, bool isRefreshing, bool isLoadingMore, Object? loadMoreError
});




}
/// @nodoc
class __$RecommendationListStateCopyWithImpl<$Res>
    implements _$RecommendationListStateCopyWith<$Res> {
  __$RecommendationListStateCopyWithImpl(this._self, this._then);

  final _RecommendationListState _self;
  final $Res Function(_RecommendationListState) _then;

/// Create a copy of RecommendationListState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? nextPageToken = freezed,Object? isRefreshing = null,Object? isLoadingMore = null,Object? loadMoreError = freezed,}) {
  return _then(_RecommendationListState(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<RecommendationRow>,nextPageToken: freezed == nextPageToken ? _self.nextPageToken : nextPageToken // ignore: cast_nullable_to_non_nullable
as String?,isRefreshing: null == isRefreshing ? _self.isRefreshing : isRefreshing // ignore: cast_nullable_to_non_nullable
as bool,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,loadMoreError: freezed == loadMoreError ? _self.loadMoreError : loadMoreError ,
  ));
}


}

// dart format on
