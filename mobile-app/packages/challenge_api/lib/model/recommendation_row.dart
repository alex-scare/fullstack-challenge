//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of challenge_api;

class RecommendationRow {
  /// Returns a new [RecommendationRow] instance.
  RecommendationRow({
    required this.itemNumber,
    required this.name,
    required this.category,
    required this.isBio,
    required this.inventoryQuantity,
    required this.recommendedQuantity,
    required this.deliveryDay,
  });

  int itemNumber;

  String name;

  String category;

  bool isBio;

  num inventoryQuantity;

  int recommendedQuantity;

  DateTime deliveryDay;

  @override
  bool operator ==(Object other) => identical(this, other) || other is RecommendationRow &&
    other.itemNumber == itemNumber &&
    other.name == name &&
    other.category == category &&
    other.isBio == isBio &&
    other.inventoryQuantity == inventoryQuantity &&
    other.recommendedQuantity == recommendedQuantity &&
    other.deliveryDay == deliveryDay;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (itemNumber.hashCode) +
    (name.hashCode) +
    (category.hashCode) +
    (isBio.hashCode) +
    (inventoryQuantity.hashCode) +
    (recommendedQuantity.hashCode) +
    (deliveryDay.hashCode);

  @override
  String toString() => 'RecommendationRow[itemNumber=$itemNumber, name=$name, category=$category, isBio=$isBio, inventoryQuantity=$inventoryQuantity, recommendedQuantity=$recommendedQuantity, deliveryDay=$deliveryDay]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'item_number'] = this.itemNumber;
      json[r'name'] = this.name;
      json[r'category'] = this.category;
      json[r'is_bio'] = this.isBio;
      json[r'inventory_quantity'] = this.inventoryQuantity;
      json[r'recommended_quantity'] = this.recommendedQuantity;
      json[r'delivery_day'] = _dateFormatter.format(this.deliveryDay.toUtc());
    return json;
  }

  /// Returns a new [RecommendationRow] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static RecommendationRow? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'item_number'), 'Required key "RecommendationRow[item_number]" is missing from JSON.');
        assert(json[r'item_number'] != null, 'Required key "RecommendationRow[item_number]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "RecommendationRow[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "RecommendationRow[name]" has a null value in JSON.');
        assert(json.containsKey(r'category'), 'Required key "RecommendationRow[category]" is missing from JSON.');
        assert(json[r'category'] != null, 'Required key "RecommendationRow[category]" has a null value in JSON.');
        assert(json.containsKey(r'is_bio'), 'Required key "RecommendationRow[is_bio]" is missing from JSON.');
        assert(json[r'is_bio'] != null, 'Required key "RecommendationRow[is_bio]" has a null value in JSON.');
        assert(json.containsKey(r'inventory_quantity'), 'Required key "RecommendationRow[inventory_quantity]" is missing from JSON.');
        assert(json[r'inventory_quantity'] != null, 'Required key "RecommendationRow[inventory_quantity]" has a null value in JSON.');
        assert(json.containsKey(r'recommended_quantity'), 'Required key "RecommendationRow[recommended_quantity]" is missing from JSON.');
        assert(json[r'recommended_quantity'] != null, 'Required key "RecommendationRow[recommended_quantity]" has a null value in JSON.');
        assert(json.containsKey(r'delivery_day'), 'Required key "RecommendationRow[delivery_day]" is missing from JSON.');
        assert(json[r'delivery_day'] != null, 'Required key "RecommendationRow[delivery_day]" has a null value in JSON.');
        return true;
      }());

      return RecommendationRow(
        itemNumber: mapValueOfType<int>(json, r'item_number')!,
        name: mapValueOfType<String>(json, r'name')!,
        category: mapValueOfType<String>(json, r'category')!,
        isBio: mapValueOfType<bool>(json, r'is_bio')!,
        inventoryQuantity: num.parse('${json[r'inventory_quantity']}'),
        recommendedQuantity: mapValueOfType<int>(json, r'recommended_quantity')!,
        deliveryDay: mapDateTime(json, r'delivery_day', r'')!,
      );
    }
    return null;
  }

  static List<RecommendationRow> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RecommendationRow>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RecommendationRow.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, RecommendationRow> mapFromJson(dynamic json) {
    final map = <String, RecommendationRow>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = RecommendationRow.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of RecommendationRow-objects as value to a dart map
  static Map<String, List<RecommendationRow>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<RecommendationRow>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = RecommendationRow.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'item_number',
    'name',
    'category',
    'is_bio',
    'inventory_quantity',
    'recommended_quantity',
    'delivery_day',
  };
}

