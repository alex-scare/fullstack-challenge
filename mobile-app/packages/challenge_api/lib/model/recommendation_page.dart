//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of challenge_api;

class RecommendationPage {
  /// Returns a new [RecommendationPage] instance.
  RecommendationPage({
    this.items = const [],
    this.nextPageToken,
  });

  List<RecommendationRow> items;

  String? nextPageToken;

  @override
  bool operator ==(Object other) => identical(this, other) || other is RecommendationPage &&
    _deepEquality.equals(other.items, items) &&
    other.nextPageToken == nextPageToken;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (items.hashCode) +
    (nextPageToken == null ? 0 : nextPageToken!.hashCode);

  @override
  String toString() => 'RecommendationPage[items=$items, nextPageToken=$nextPageToken]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'items'] = this.items;
    if (this.nextPageToken != null) {
      json[r'next_page_token'] = this.nextPageToken;
    } else {
      json[r'next_page_token'] = null;
    }
    return json;
  }

  /// Returns a new [RecommendationPage] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static RecommendationPage? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'items'), 'Required key "RecommendationPage[items]" is missing from JSON.');
        assert(json[r'items'] != null, 'Required key "RecommendationPage[items]" has a null value in JSON.');
        return true;
      }());

      return RecommendationPage(
        items: RecommendationRow.listFromJson(json[r'items']),
        nextPageToken: mapValueOfType<String>(json, r'next_page_token'),
      );
    }
    return null;
  }

  static List<RecommendationPage> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RecommendationPage>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RecommendationPage.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, RecommendationPage> mapFromJson(dynamic json) {
    final map = <String, RecommendationPage>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = RecommendationPage.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of RecommendationPage-objects as value to a dart map
  static Map<String, List<RecommendationPage>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<RecommendationPage>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = RecommendationPage.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'items',
  };
}

