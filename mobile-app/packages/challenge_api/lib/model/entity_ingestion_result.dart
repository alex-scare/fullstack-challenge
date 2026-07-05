//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of challenge_api;

class EntityIngestionResult {
  /// Returns a new [EntityIngestionResult] instance.
  EntityIngestionResult({
    required this.entity,
    required this.processedRows,
    required this.failedRows,
    required this.duplicateRows,
    required this.warningRows,
  });

  EntityIngestionResultEntityEnum entity;

  int processedRows;

  int failedRows;

  int duplicateRows;

  int warningRows;

  @override
  bool operator ==(Object other) => identical(this, other) || other is EntityIngestionResult &&
    other.entity == entity &&
    other.processedRows == processedRows &&
    other.failedRows == failedRows &&
    other.duplicateRows == duplicateRows &&
    other.warningRows == warningRows;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (entity.hashCode) +
    (processedRows.hashCode) +
    (failedRows.hashCode) +
    (duplicateRows.hashCode) +
    (warningRows.hashCode);

  @override
  String toString() => 'EntityIngestionResult[entity=$entity, processedRows=$processedRows, failedRows=$failedRows, duplicateRows=$duplicateRows, warningRows=$warningRows]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'entity'] = this.entity;
      json[r'processed_rows'] = this.processedRows;
      json[r'failed_rows'] = this.failedRows;
      json[r'duplicate_rows'] = this.duplicateRows;
      json[r'warning_rows'] = this.warningRows;
    return json;
  }

  /// Returns a new [EntityIngestionResult] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static EntityIngestionResult? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'entity'), 'Required key "EntityIngestionResult[entity]" is missing from JSON.');
        assert(json[r'entity'] != null, 'Required key "EntityIngestionResult[entity]" has a null value in JSON.');
        assert(json.containsKey(r'processed_rows'), 'Required key "EntityIngestionResult[processed_rows]" is missing from JSON.');
        assert(json[r'processed_rows'] != null, 'Required key "EntityIngestionResult[processed_rows]" has a null value in JSON.');
        assert(json.containsKey(r'failed_rows'), 'Required key "EntityIngestionResult[failed_rows]" is missing from JSON.');
        assert(json[r'failed_rows'] != null, 'Required key "EntityIngestionResult[failed_rows]" has a null value in JSON.');
        assert(json.containsKey(r'duplicate_rows'), 'Required key "EntityIngestionResult[duplicate_rows]" is missing from JSON.');
        assert(json[r'duplicate_rows'] != null, 'Required key "EntityIngestionResult[duplicate_rows]" has a null value in JSON.');
        assert(json.containsKey(r'warning_rows'), 'Required key "EntityIngestionResult[warning_rows]" is missing from JSON.');
        assert(json[r'warning_rows'] != null, 'Required key "EntityIngestionResult[warning_rows]" has a null value in JSON.');
        return true;
      }());

      return EntityIngestionResult(
        entity: EntityIngestionResultEntityEnum.fromJson(json[r'entity'])!,
        processedRows: mapValueOfType<int>(json, r'processed_rows')!,
        failedRows: mapValueOfType<int>(json, r'failed_rows')!,
        duplicateRows: mapValueOfType<int>(json, r'duplicate_rows')!,
        warningRows: mapValueOfType<int>(json, r'warning_rows')!,
      );
    }
    return null;
  }

  static List<EntityIngestionResult> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <EntityIngestionResult>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = EntityIngestionResult.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, EntityIngestionResult> mapFromJson(dynamic json) {
    final map = <String, EntityIngestionResult>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = EntityIngestionResult.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of EntityIngestionResult-objects as value to a dart map
  static Map<String, List<EntityIngestionResult>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<EntityIngestionResult>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = EntityIngestionResult.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'entity',
    'processed_rows',
    'failed_rows',
    'duplicate_rows',
    'warning_rows',
  };
}


class EntityIngestionResultEntityEnum {
  /// Instantiate a new enum with the provided [value].
  const EntityIngestionResultEntityEnum._(this.value);

  /// The underlying value of this enum member.
  final String value;

  @override
  String toString() => value;

  String toJson() => value;

  static const items = EntityIngestionResultEntityEnum._(r'items');
  static const orderableItems = EntityIngestionResultEntityEnum._(r'orderable_items');
  static const inventory = EntityIngestionResultEntityEnum._(r'inventory');
  static const orderRecommendations = EntityIngestionResultEntityEnum._(r'order_recommendations');

  /// List of all possible values in this [enum][EntityIngestionResultEntityEnum].
  static const values = <EntityIngestionResultEntityEnum>[
    items,
    orderableItems,
    inventory,
    orderRecommendations,
  ];

  static EntityIngestionResultEntityEnum? fromJson(dynamic value) => EntityIngestionResultEntityEnumTypeTransformer().decode(value);

  static List<EntityIngestionResultEntityEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <EntityIngestionResultEntityEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = EntityIngestionResultEntityEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [EntityIngestionResultEntityEnum] to String,
/// and [decode] dynamic data back to [EntityIngestionResultEntityEnum].
class EntityIngestionResultEntityEnumTypeTransformer {
  factory EntityIngestionResultEntityEnumTypeTransformer() => _instance ??= const EntityIngestionResultEntityEnumTypeTransformer._();

  const EntityIngestionResultEntityEnumTypeTransformer._();

  String encode(EntityIngestionResultEntityEnum data) => data.value;

  /// Decodes a [dynamic value][data] to a EntityIngestionResultEntityEnum.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  EntityIngestionResultEntityEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data != null) {
      switch (data) {
        case r'items': return EntityIngestionResultEntityEnum.items;
        case r'orderable_items': return EntityIngestionResultEntityEnum.orderableItems;
        case r'inventory': return EntityIngestionResultEntityEnum.inventory;
        case r'order_recommendations': return EntityIngestionResultEntityEnum.orderRecommendations;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// Singleton [EntityIngestionResultEntityEnumTypeTransformer] instance.
  static EntityIngestionResultEntityEnumTypeTransformer? _instance;
}


