//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of challenge_api;

class CategoryOption {
  /// Returns a new [CategoryOption] instance.
  CategoryOption({
    required this.category,
  });

  String category;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CategoryOption &&
    other.category == category;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (category.hashCode);

  @override
  String toString() => 'CategoryOption[category=$category]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'category'] = this.category;
    return json;
  }

  /// Returns a new [CategoryOption] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CategoryOption? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'category'), 'Required key "CategoryOption[category]" is missing from JSON.');
        assert(json[r'category'] != null, 'Required key "CategoryOption[category]" has a null value in JSON.');
        return true;
      }());

      return CategoryOption(
        category: mapValueOfType<String>(json, r'category')!,
      );
    }
    return null;
  }

  static List<CategoryOption> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CategoryOption>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CategoryOption.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CategoryOption> mapFromJson(dynamic json) {
    final map = <String, CategoryOption>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CategoryOption.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CategoryOption-objects as value to a dart map
  static Map<String, List<CategoryOption>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CategoryOption>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CategoryOption.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'category',
  };
}

