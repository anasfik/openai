import 'package:dart_openai/src/core/builder/base_api_url.dart';
import 'package:dart_openai/src/core/config/client_config.dart';
import 'package:dart_openai/src/core/constants/strings.dart';
import 'package:dart_openai/src/core/networking/client.dart';

/// The project-scoped webhook endpoints API (`/webhook_endpoints`).
class OpenAIWebhookEndpoints {
  final OpenAIClientConfig? _config;

  OpenAIWebhookEndpoints([this._config]);

  String get _endpoint => OpenAIStrings.endpoints.webhookEndpoints;

  /// Lists webhook endpoints.
  Future<List<Map<String, dynamic>>> list({int? limit, String? after}) async {
    return OpenAINetworkingClient.get<List<Map<String, dynamic>>>(
      from: BaseApiUrlBuilder.buildWithQuery(
        endpoint: _endpoint,
        query: {
          if (limit != null) 'limit': limit.toString(),
          if (after != null) 'after': after,
        },
        config: _config,
      ),
      onSuccess: _extractData,
      config: _config,
    );
  }

  /// Creates a webhook endpoint with a flexible body
  /// (`name`, `url`, `event_types`).
  Future<Map<String, dynamic>> create(Map<String, dynamic> body) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, _endpoint),
      body: body,
      onSuccess: (response) => response,
      config: _config,
    );
  }

  /// Retrieves a webhook endpoint.
  Future<Map<String, dynamic>> retrieve(
      {required String webhookEndpointId}) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(_config, _endpoint, webhookEndpointId),
      onSuccess: (response) => response,
      config: _config,
    );
  }

  /// Updates a webhook endpoint with a flexible body.
  Future<Map<String, dynamic>> update({
    required String webhookEndpointId,
    required Map<String, dynamic> body,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_config, _endpoint, webhookEndpointId),
      body: body,
      onSuccess: (response) => response,
      config: _config,
    );
  }

  /// Deletes a webhook endpoint.
  Future<Map<String, dynamic>> delete(
      {required String webhookEndpointId}) async {
    return OpenAINetworkingClient.delete(
      from: BaseApiUrlBuilder.buildFor(_config, _endpoint, webhookEndpointId),
      onSuccess: (response) => response,
      config: _config,
    );
  }

  /// Rotates the signing secret of a webhook endpoint.
  Future<Map<String, dynamic>> rotateSecret({
    required String webhookEndpointId,
    Map<String, dynamic> body = const {},
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(
          _config, '$_endpoint/$webhookEndpointId/rotate_secret'),
      body: body,
      onSuccess: (response) => response,
      config: _config,
    );
  }

  /// Sends a test event to a webhook endpoint (`event_type` in body).
  Future<Map<String, dynamic>> test({
    required String webhookEndpointId,
    required Map<String, dynamic> body,
  }) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(
          _config, '$_endpoint/$webhookEndpointId/test'),
      body: body,
      onSuccess: (response) => response,
      config: _config,
    );
  }

  /// Lists supported webhook event types. The spec returns `data` as a list
  /// of strings; each entry is wrapped as `{'type': ...}` for a uniform
  /// `List<Map>` shape with the other list methods.
  Future<List<Map<String, dynamic>>> listEventTypes() async {
    return OpenAINetworkingClient.get<List<Map<String, dynamic>>>(
      from: BaseApiUrlBuilder.buildFor(
          _config, OpenAIStrings.endpoints.webhookEventTypes),
      onSuccess: _extractData,
      config: _config,
    );
  }

  static List<Map<String, dynamic>> _extractData(
      Map<String, dynamic> response) {
    final data = response['data'] as List<dynamic>? ?? [];
    // Event-type lists contain plain strings; wrap them uniformly.
    return data.map((item) {
      if (item is Map<String, dynamic>) return item;
      return {'type': item.toString()};
    }).toList();
  }
}
