import 'package:dart_openai/src/core/builder/base_api_url.dart';
import 'package:dart_openai/src/core/config/client_config.dart';
import 'package:dart_openai/src/core/constants/strings.dart';
import 'package:dart_openai/src/core/networking/client.dart';

/// The ChatKit API (`/chatkit/sessions`, `/chatkit/threads`).
///
/// ChatKit requires the `OpenAI-Beta: chatkit_beta=v1` header. When this
/// client is constructed with a config, the header is merged in
/// automatically (unless already present in `extraHeaders`).
class OpenAIChatKit {
  final OpenAIClientConfig? _config;

  OpenAIChatKit([this._config]);

  String get _endpoint => OpenAIStrings.endpoints.chatkit;

  OpenAIClientConfig? get _effectiveConfig {
    final config = _config;
    if (config == null || config.extraHeaders.containsKey('OpenAI-Beta')) {
      return config;
    }
    return OpenAIClientConfig(
      apiKey: config.apiKey,
      organization: config.organization,
      baseUrl: config.baseUrl,
      version: config.version,
      requestsTimeOut: config.requestsTimeOut,
      retryPolicy: config.retryPolicy,
      azure: config.azure,
      extraHeaders: {
        ...config.extraHeaders,
        'OpenAI-Beta': 'chatkit_beta=v1',
      },
    );
  }

  /// Creates a ChatKit session with a flexible body
  /// (`workflow`, `user`, ... per the spec).
  Future<Map<String, dynamic>> createSession(Map<String, dynamic> body) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(_effectiveConfig, '$_endpoint/sessions'),
      body: body,
      onSuccess: (response) => response,
      config: _effectiveConfig,
    );
  }

  /// Cancels a ChatKit session.
  Future<Map<String, dynamic>> cancelSession(
      {required String sessionId}) async {
    return OpenAINetworkingClient.post(
      to: BaseApiUrlBuilder.buildFor(
          _effectiveConfig, '$_endpoint/sessions/$sessionId/cancel'),
      body: const {},
      onSuccess: (response) => response,
      config: _effectiveConfig,
    );
  }

  /// Lists ChatKit threads, optionally filtered by [user].
  Future<List<Map<String, dynamic>>> listThreads({
    String? user,
    int? limit,
    String? order,
    String? after,
    String? before,
  }) async {
    return OpenAINetworkingClient.get<List<Map<String, dynamic>>>(
      from: BaseApiUrlBuilder.buildWithQuery(
        endpoint: '$_endpoint/threads',
        query: {
          if (user != null) 'user': user,
          if (limit != null) 'limit': limit.toString(),
          if (order != null) 'order': order,
          if (after != null) 'after': after,
          if (before != null) 'before': before,
        },
        config: _effectiveConfig,
      ),
      onSuccess: _extractData,
      config: _effectiveConfig,
    );
  }

  /// Retrieves a ChatKit thread.
  Future<Map<String, dynamic>> getThread({required String threadId}) async {
    return OpenAINetworkingClient.get(
      from: BaseApiUrlBuilder.buildFor(
          _effectiveConfig, '$_endpoint/threads', threadId),
      onSuccess: (response) => response,
      config: _effectiveConfig,
    );
  }

  /// Deletes a ChatKit thread.
  Future<Map<String, dynamic>> deleteThread({required String threadId}) async {
    return OpenAINetworkingClient.delete(
      from: BaseApiUrlBuilder.buildFor(
          _effectiveConfig, '$_endpoint/threads', threadId),
      onSuccess: (response) => response,
      config: _effectiveConfig,
    );
  }

  /// Lists items of a ChatKit thread.
  Future<List<Map<String, dynamic>>> listThreadItems({
    required String threadId,
    int? limit,
    String? order,
    String? after,
    String? before,
  }) async {
    return OpenAINetworkingClient.get<List<Map<String, dynamic>>>(
      from: BaseApiUrlBuilder.buildWithQuery(
        endpoint: '$_endpoint/threads/$threadId/items',
        query: {
          if (limit != null) 'limit': limit.toString(),
          if (order != null) 'order': order,
          if (after != null) 'after': after,
          if (before != null) 'before': before,
        },
        config: _effectiveConfig,
      ),
      onSuccess: _extractData,
      config: _effectiveConfig,
    );
  }

  static List<Map<String, dynamic>> _extractData(
      Map<String, dynamic> response) {
    return (response['data'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .toList();
  }
}
