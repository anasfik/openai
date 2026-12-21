import 'package:meta/meta.dart';

import '../config/client_config.dart';
import '../constants/config.dart';

/// This class is responsible for  building the API url for all the requests endpoints
@immutable
@internal
abstract class BaseApiUrlBuilder {
  /// This is used to build the API url for all the requests, it will return a [String].
  ///
  ///
  /// [endpoint] is the endpoint of the request.
  /// if an [id] is provided, it will be added to the url as well.
  /// if a [query] is provided, it will be added to the url as well.
  @internal
  static String build(String endpoint,
      [String? id, String? query, OpenAIClientConfig? config]) {
    final baseUrl = config?.baseUrl ?? OpenAIConfig.baseUrl;
    final version = config?.version ?? OpenAIConfig.version;
    final usedEndpoint = _handleEndpointsStarting(endpoint);

    var apiLink = baseUrl;
    apiLink += '/$version';
    apiLink += usedEndpoint;

    if (id != null) {
      apiLink += '/$id';
    } else if (query != null) {
      apiLink += '?$query';
    }

    return apiLink;
  }

  /// Same as [build], but with an explicit per-client [config].
  @internal
  static String buildFor(OpenAIClientConfig? config, String endpoint,
      [String? id, String? query]) {
    return build(endpoint, id, query, config);
  }

  static String buildWithQuery({
    required String endpoint,
    required Map<String, String> query,
    String? id,
    OpenAIClientConfig? config,
  }) {
    final baseUrl = config?.baseUrl ?? OpenAIConfig.baseUrl;
    final version = config?.version ?? OpenAIConfig.version;
    final usedEndpoint = _handleEndpointsStarting(endpoint);

    var apiLink = baseUrl;
    apiLink += '/$version';
    apiLink += usedEndpoint;

    if (id != null && id.isNotEmpty) {
      apiLink = '$apiLink/$id';
    }

    if (query.isNotEmpty) {
      apiLink += Uri(queryParameters: query).toString();
    }

    return apiLink;
  }

  /// Like [buildWithQuery] but supports repeated query parameters
  /// (array params such as `project_ids`, `event_types[]`).
  static String buildWithQueryAll({
    required String endpoint,
    required Map<String, List<String>> query,
    String? id,
    OpenAIClientConfig? config,
  }) {
    final baseUrl = config?.baseUrl ?? OpenAIConfig.baseUrl;
    final version = config?.version ?? OpenAIConfig.version;
    final usedEndpoint = _handleEndpointsStarting(endpoint);

    var apiLink = baseUrl;
    apiLink += '/$version';
    apiLink += usedEndpoint;

    if (id != null && id.isNotEmpty) {
      apiLink = '$apiLink/$id';
    }

    if (query.isNotEmpty) {
      final qs = [
        for (final e in query.entries)
          for (final v in e.value)
            '${Uri.encodeQueryComponent(e.key)}=${Uri.encodeQueryComponent(v)}',
      ].join('&');
      apiLink += '?$qs';
    }

    return apiLink;
  }

  // This is used to handle the endpoints that don't start with a slash.
  static String _handleEndpointsStarting(String endpoint) {
    return endpoint.startsWith('/') ? endpoint : '/$endpoint';
  }
}
