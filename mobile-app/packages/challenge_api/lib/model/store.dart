//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of challenge_api;

class Store {
  /// Returns a new [Store] instance.
  Store({
    required this.storeId,
  });

  String storeId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is Store &&
    other.storeId == storeId;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (storeId.hashCode);

  @override
  String toString() => 'Store[storeId=$storeId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'store_id'] = this.storeId;
    return json;
  }

  /// Returns a new [Store] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static Store? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'store_id'), 'Required key "Store[store_id]" is missing from JSON.');
        assert(json[r'store_id'] != null, 'Required key "Store[store_id]" has a null value in JSON.');
        return true;
      }());

      return Store(
        storeId: mapValueOfType<String>(json, r'store_id')!,
      );
    }
    return null;
  }

  static List<Store> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Store>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Store.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, Store> mapFromJson(dynamic json) {
    final map = <String, Store>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = Store.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of Store-objects as value to a dart map
  static Map<String, List<Store>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<Store>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = Store.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'store_id',
  };
}

