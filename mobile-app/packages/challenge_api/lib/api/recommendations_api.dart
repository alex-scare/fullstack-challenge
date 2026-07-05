//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of challenge_api;


class RecommendationsApi {
  RecommendationsApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Performs an HTTP 'GET /v1/stores/{store_id}/recommendation-categories' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] storeId (required):
  ///
  /// * [DateTime] orderingDay (required):
  Future<Response> listRecommendationCategoriesWithHttpInfo(String storeId, DateTime orderingDay, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/stores/{store_id}/recommendation-categories'
      .replaceAll('{store_id}', storeId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

      queryParams.addAll(_queryParams('', 'ordering_day', orderingDay));

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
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
  /// * [String] storeId (required):
  ///
  /// * [DateTime] orderingDay (required):
  Future<CategoryListResponse?> listRecommendationCategories(String storeId, DateTime orderingDay, { Future<void>? abortTrigger, }) async {
    final response = await listRecommendationCategoriesWithHttpInfo(storeId, orderingDay, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'CategoryListResponse',) as CategoryListResponse;
    
    }
    return null;
  }

  /// Performs an HTTP 'GET /v1/stores/{store_id}/recommendations' operation and returns the [Response].
  /// Parameters:
  ///
  /// * [String] storeId (required):
  ///
  /// * [DateTime] orderingDay (required):
  ///
  /// * [int] limit:
  ///
  /// * [String] pageToken:
  ///
  /// * [int] itemNumber:
  ///
  /// * [String] name:
  ///
  /// * [String] category:
  ///
  /// * [bool] isBio:
  ///
  /// * [num] inventoryQuantityMin:
  ///
  /// * [num] inventoryQuantityMax:
  ///
  /// * [int] recommendedQuantityMin:
  ///
  /// * [int] recommendedQuantityMax:
  ///
  /// * [DateTime] deliveryDay:
  Future<Response> listRecommendationsWithHttpInfo(String storeId, DateTime orderingDay, { int? limit, String? pageToken, int? itemNumber, String? name, String? category, bool? isBio, num? inventoryQuantityMin, num? inventoryQuantityMax, int? recommendedQuantityMin, int? recommendedQuantityMax, DateTime? deliveryDay, Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/stores/{store_id}/recommendations'
      .replaceAll('{store_id}', storeId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

      queryParams.addAll(_queryParams('', 'ordering_day', orderingDay));
    if (limit != null) {
      queryParams.addAll(_queryParams('', 'limit', limit));
    }
    if (pageToken != null) {
      queryParams.addAll(_queryParams('', 'page_token', pageToken));
    }
    if (itemNumber != null) {
      queryParams.addAll(_queryParams('', 'item_number', itemNumber));
    }
    if (name != null) {
      queryParams.addAll(_queryParams('', 'name', name));
    }
    if (category != null) {
      queryParams.addAll(_queryParams('', 'category', category));
    }
    if (isBio != null) {
      queryParams.addAll(_queryParams('', 'is_bio', isBio));
    }
    if (inventoryQuantityMin != null) {
      queryParams.addAll(_queryParams('', 'inventory_quantity_min', inventoryQuantityMin));
    }
    if (inventoryQuantityMax != null) {
      queryParams.addAll(_queryParams('', 'inventory_quantity_max', inventoryQuantityMax));
    }
    if (recommendedQuantityMin != null) {
      queryParams.addAll(_queryParams('', 'recommended_quantity_min', recommendedQuantityMin));
    }
    if (recommendedQuantityMax != null) {
      queryParams.addAll(_queryParams('', 'recommended_quantity_max', recommendedQuantityMax));
    }
    if (deliveryDay != null) {
      queryParams.addAll(_queryParams('', 'delivery_day', deliveryDay));
    }

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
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
  /// * [String] storeId (required):
  ///
  /// * [DateTime] orderingDay (required):
  ///
  /// * [int] limit:
  ///
  /// * [String] pageToken:
  ///
  /// * [int] itemNumber:
  ///
  /// * [String] name:
  ///
  /// * [String] category:
  ///
  /// * [bool] isBio:
  ///
  /// * [num] inventoryQuantityMin:
  ///
  /// * [num] inventoryQuantityMax:
  ///
  /// * [int] recommendedQuantityMin:
  ///
  /// * [int] recommendedQuantityMax:
  ///
  /// * [DateTime] deliveryDay:
  Future<RecommendationPage?> listRecommendations(String storeId, DateTime orderingDay, { int? limit, String? pageToken, int? itemNumber, String? name, String? category, bool? isBio, num? inventoryQuantityMin, num? inventoryQuantityMax, int? recommendedQuantityMin, int? recommendedQuantityMax, DateTime? deliveryDay, Future<void>? abortTrigger, }) async {
    final response = await listRecommendationsWithHttpInfo(storeId, orderingDay, limit: limit, pageToken: pageToken, itemNumber: itemNumber, name: name, category: category, isBio: isBio, inventoryQuantityMin: inventoryQuantityMin, inventoryQuantityMax: inventoryQuantityMax, recommendedQuantityMin: recommendedQuantityMin, recommendedQuantityMax: recommendedQuantityMax, deliveryDay: deliveryDay, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'RecommendationPage',) as RecommendationPage;
    
    }
    return null;
  }
}
