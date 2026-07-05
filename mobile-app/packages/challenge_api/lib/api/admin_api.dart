//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of challenge_api;


class AdminApi {
  AdminApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Performs an HTTP 'POST /v1/admin/ingestions/csv' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [MultipartFile] items:
  ///
  /// * [MultipartFile] orderableItems:
  ///
  /// * [MultipartFile] inventory:
  ///
  /// * [MultipartFile] orderRecommendations:
  Future<Response> ingestCsvWithHttpInfo({ MultipartFile? items, MultipartFile? orderableItems, MultipartFile? inventory, MultipartFile? orderRecommendations, Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/admin/ingestions/csv';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['multipart/form-data'];

    bool hasFields = false;
    final mp = MultipartRequest('POST', Uri.parse(path));
    if (items != null) {
      hasFields = true;
      mp.fields[r'items'] = items.field;
      mp.files.add(items);
    }
    if (orderableItems != null) {
      hasFields = true;
      mp.fields[r'orderable_items'] = orderableItems.field;
      mp.files.add(orderableItems);
    }
    if (inventory != null) {
      hasFields = true;
      mp.fields[r'inventory'] = inventory.field;
      mp.files.add(inventory);
    }
    if (orderRecommendations != null) {
      hasFields = true;
      mp.fields[r'order_recommendations'] = orderRecommendations.field;
      mp.files.add(orderRecommendations);
    }
    if (hasFields) {
      postBody = mp;
    }

    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Parameters:
  ///
  /// * [MultipartFile] items:
  ///
  /// * [MultipartFile] orderableItems:
  ///
  /// * [MultipartFile] inventory:
  ///
  /// * [MultipartFile] orderRecommendations:
  Future<IngestionResponse?> ingestCsv({ MultipartFile? items, MultipartFile? orderableItems, MultipartFile? inventory, MultipartFile? orderRecommendations, Future<void>? abortTrigger, }) async {
    final response = await ingestCsvWithHttpInfo(items: items, orderableItems: orderableItems, inventory: inventory, orderRecommendations: orderRecommendations, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'IngestionResponse',) as IngestionResponse;
    
    }
    return null;
  }
}
